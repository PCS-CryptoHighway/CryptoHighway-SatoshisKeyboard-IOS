//
//  CaravanTopupsRepository.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 07.11.2025.
//

import Combine
import Foundation

final class CaravanTopupsRepository {
    static let shared = CaravanTopupsRepository()
    private init() {}

    // MARK: - Cache model
    private struct CachedList<Value> {
        let value: Value
        let expiry: Date
        var isExpired: Bool { Date() >= expiry }
    }

    // MARK: - Config
    /// Top-up kataloğu nadiren değişir: TTL’i uzun tutabilirsin (ör. 24 saat).
    private let ttl: TimeInterval = 24 * 60 * 60
    private let queue = DispatchQueue(
        label: "CaravanTopupsRepository.CacheQueue",
        qos: .userInitiated
    )

    // MARK: - State
    private var allCache: CachedList<[CaravanTopups]>?
    private var isFetchingAll = false

    // Opsiyonel: server-side filtre ile tek seferlik çekimleri hızlandırmak istersen
    private var perCurrencyCache: [String: CachedList<[CaravanTopups]>] = [:]
    private var isFetchingPerCurrency: Set<String> = []

    // MARK: - Public API

    /// Tüm top-upları getirir (cache geçerliyse cache döner).
    func fetchAll(forceRefresh: Bool = false, prefetchLimit: Int = 20)
        -> AnyPublisher<[CaravanTopups], Error>
    {
        // 1) Geçerli cache varsa döndür
        if !forceRefresh, let c = queue.sync(execute: { allCache }),
            !c.isExpired
        {
            return Just(c.value).setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        // 2) Hâlihazırda fetch ediliyorsa: varsa cache’i döndür, yoksa boş bir Just([]) (UI "loading" gösterecek)
        if queue.sync(execute: { isFetchingAll }) {
            if let c = queue.sync(execute: { allCache }) {
                return Just(c.value).setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            } else {
                return Just<[CaravanTopups]>([])
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { isFetchingAll = true }

        // 3) Token al → tüm sayfaları tüket
        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap {
                [weak self] token -> AnyPublisher<[CaravanTopups], Error> in
                guard let self = self else {
                    return Fail(error: RepositoryCancelled())
                        .eraseToAnyPublisher()
                }
                return self.fetchAllPages(token: token, limit: prefetchLimit)
            }
            .map { [weak self] items -> [CaravanTopups] in
                guard let self = self else { return items }
                let deduped = Self.dedup(items, by: \.id)
                self.queue.async {
                    self.allCache = CachedList(
                        value: deduped,
                        expiry: Date().addingTimeInterval(self.ttl)
                    )
                }
                return deduped
            }
            .handleEvents(receiveCompletion: { [weak self] _ in
                self?.queue.async { self?.isFetchingAll = false }
            })
            .eraseToAnyPublisher()
    }

    /// Sadece belirli bir currency için liste döndürür.
    /// Varsayılan client-side filtre; ihtiyaç halinde forceServerFilter ile server-side çağrı yapılabilir.
    func fetchByCurrency(
        _ currency: String,
        forceServerFilter: Bool = false,
        prefetchLimit: Int = 20
    ) -> AnyPublisher<[CaravanTopups], Error> {

        let normalized = currency.buyukHarf(.kod)

        // Client-side: önce tüm listeyi al, sonra filtrele
        guard forceServerFilter else {
            return fetchAll(forceRefresh: false, prefetchLimit: prefetchLimit)
                .map { all in
                    all.filter { $0.currency.buyukHarf(.kod) == normalized }
                }
                .eraseToAnyPublisher()
        }

        // Server-side filter (opsiyonel yol)
        // Geçerli per-currency cache varsa dön
        if let c = queue.sync(execute: { perCurrencyCache[normalized] }),
            !c.isExpired
        {
            return Just(c.value).setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        // Zaten çekiliyorsa mevcut cache’i ver ya da boş dön
        if queue.sync(execute: { isFetchingPerCurrency.contains(normalized) }) {
            if let c = queue.sync(execute: { perCurrencyCache[normalized] }) {
                return Just(c.value).setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            } else {
                return Just<[CaravanTopups]>([])
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingPerCurrency.insert(normalized) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<[CaravanTopups], Error> in
                self.fetchAllPages(
                    token: token,
                    limit: prefetchLimit,
                    query: normalized
                )
            }
            .map { [weak self] items -> [CaravanTopups] in
                guard let self = self else { return items }
                let deduped = Self.dedup(items, by: \.id)
                self.queue.async {
                    self.perCurrencyCache[normalized] = CachedList(
                        value: deduped,
                        expiry: Date().addingTimeInterval(self.ttl)
                    )
                }
                return deduped
            }
            .handleEvents(receiveCompletion: { [weak self] _ in
                self?.queue.async {
                    self?.isFetchingPerCurrency.remove(normalized)
                }
            })
            .eraseToAnyPublisher()
    }

    /// Cache’i temizler (all + per-currency).
    func invalidate() {
        queue.async {
            self.allCache = nil
            self.perCurrencyCache.removeAll()
        }
    }

    func verifyPurchase(topupId: String, transactionId: String) -> AnyPublisher<
        PurchaseVerificationResponse, Error
    > {
        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }  // Auth hatasını genel Error'a çevir
            .flatMap { token in
                CaravanTopupsService.shared.verifyPurchase(
                    topupId: topupId,
                    transactionId: transactionId,
                    bearerToken: token
                )
                .mapError { $0 as Error }  // APIError'ı genel Error'a çevir
            }
            .eraseToAnyPublisher()
    }

    // MARK: - Paging helper

    /// Tüm sayfaları tüketir; `query` verildiyse `currency==QUERY` olarak server-side filtre uygular.
    private func fetchAllPages(
        token: String,
        limit: Int,
        query: String? = nil,
        startCursor: String? = nil,
        acc: [CaravanTopups] = []
    ) -> AnyPublisher<[CaravanTopups], Error> {

        CaravanTopupsService.shared.getCaravanTopups(
            limit: limit,
            cursor: startCursor,
            query: query,
            bearerToken: token
        )
        .mapError { $0 as Error }
        .flatMap { [weak self] resp -> AnyPublisher<[CaravanTopups], Error> in
            let nextAcc = acc + (resp.data ?? [])
            // devam var mı?
            if let next = resp.cursor, !next.isEmpty {
                return self?.fetchAllPages(
                    token: token,
                    limit: limit,
                    query: query,
                    startCursor: next,
                    acc: nextAcc
                )
                    ?? Just(nextAcc).setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            } else {
                return Just(nextAcc).setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }
        .eraseToAnyPublisher()
    }

    // MARK: - Utils

    private static func dedup<T, K: Hashable>(
        _ items: [T],
        by keyPath: KeyPath<T, K>
    ) -> [T] {
        var seen = Set<K>()
        var result: [T] = []
        result.reserveCapacity(items.count)
        for item in items {
            let k = item[keyPath: keyPath]
            if seen.insert(k).inserted { result.append(item) }
        }
        return result
    }

    private struct RepositoryCancelled: Error {}
}
