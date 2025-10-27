//
//  StoreItemsRepository.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 23.10.2025.
//

import Foundation
import Combine

final class StoreItemsRepository {
    static let shared = StoreItemsRepository()
    private init () {}

    // MARK: - Types

    /// Liste cache’ini arama/sıralama parametrelerine göre ayırmak için key
    struct QueryKey: Hashable {
        let searchText: String?
        let sort: String?            // "asc" | "desc" | nil
        let gameId: String?

        func normalizedSortForService() -> String? {
            guard let sort, !sort.isEmpty else { return nil }
            return sort    // service zaten "price:\(sort)" yapıyor
        }
    }

    /// Genel paged cache yapısı
    private struct CachedPage<Value> {
        let value: Value
        let nextCursor: String?
        let expiry: Date
        var isExpired: Bool { Date() >= expiry }
    }

    // MARK: - Settings & State

    private let ttl: TimeInterval = 60 * 5
    private let queue = DispatchQueue(label: "StoreItemsRepository.CacheQueue", qos: .userInitiated)

    // Store Items cache (parametreye göre ayrı tutulur)
    private var itemsCache: [QueryKey: CachedPage<[StoreItem]>] = [:]
    private var isFetchingFirstPage: Set<QueryKey> = []
    private var isFetchingNextPage: Set<QueryKey> = []

    // User Bids cache (tek akış: kullanıcıya göre)
    private struct BidsKey: Hashable { let userId: String }
    private var bidsCache: [BidsKey: CachedPage<[BidStoreItem]>] = [:]
    private var isFetchingBidsFirstPage: Set<BidsKey> = []
    private var isFetchingBidsNextPage: Set<BidsKey> = []

    // MARK: - Public API (Store Items)

    /// İlk sayfayı getirir; cache geçerliyse cache döner.
    func fetchStoreItemsFirstPage(limit: Int = 10,
                                  key: QueryKey,
                                  forceRefresh: Bool = false)
    -> AnyPublisher<(items: [StoreItem], nextCursor: String?), Error> {

        if !forceRefresh, let c = queue.sync(execute: { itemsCache[key] }), !c.isExpired {
            return Just((items: c.value, nextCursor: c.nextCursor))
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingFirstPage.contains(key) }) {
            // Zaten bir first page isteği varsa mevcut cache’i döndür.
            if let c = queue.sync(execute: { itemsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingFirstPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getStoreItems(
                    limit: limit,
                    bearerToken: token,
                    cursor: nil,
                    searchText: key.searchText,
                    sort: key.normalizedSortForService(),
                    gameId: key.gameId
                )
                .mapError { $0 as Error }
            }
            .map { resp -> (items: [StoreItem], nextCursor: String?) in
                (resp.data ?? [], resp.cursor)
            }
            .handleEvents(receiveOutput: { [weak self] output in
                guard let self = self else { return }
                self.queue.async {
                    self.itemsCache[key] = CachedPage(
                        value: output.items,
                        nextCursor: output.nextCursor,
                        expiry: Date().addingTimeInterval(self.ttl)
                    )
                }
            }, receiveCompletion: { [weak self] _ in
                self?.queue.async { _ = self?.isFetchingFirstPage.remove(key) }
            })
            .eraseToAnyPublisher()
    }

    /// Sonraki sayfayı getirir; mevcut cache ile birleştirir.
    func fetchStoreItemsNextPage(limit: Int = 10,
                                 key: QueryKey)
    -> AnyPublisher<(items: [StoreItem], nextCursor: String?), Error> {

        let cursor = queue.sync { itemsCache[key]?.nextCursor }
        guard let cursor, !cursor.isEmpty else {
            return Fail(error: RepoError.noMorePages).eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingNextPage.contains(key) }) {
            if let c = queue.sync(execute: { itemsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingNextPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getStoreItems(
                    limit: limit,
                    bearerToken: token,
                    cursor: cursor,
                    searchText: key.searchText,
                    sort: key.normalizedSortForService(),
                    gameId: key.gameId
                )
                .mapError { $0 as Error }
            }
            .map { [weak self] resp -> (items: [StoreItem], nextCursor: String?) in
                guard let self = self else { return (resp.data ?? [], resp.cursor) }

                let merged: [StoreItem] = self.queue.sync {
                    let existing = self.itemsCache[key]?.value ?? []
                    let combined = existing + (resp.data ?? [])
                    let deduped = Self.dedup(combined, by: \.id)
                    self.itemsCache[key] = CachedPage(
                        value: deduped,
                        nextCursor: resp.cursor,
                        expiry: Date().addingTimeInterval(self.ttl)
                    )
                    return deduped
                }
                return (items: merged, nextCursor: resp.cursor)
            }
            .handleEvents(receiveCompletion: { [weak self] _ in
                self?.queue.async { _ = self?.isFetchingNextPage.remove(key) }
            })
            .eraseToAnyPublisher()
    }

    /// Parametreye göre sadece o sorgunun cache’ini temizler.
    func invalidateItems(for key: QueryKey) {
        queue.async { self.itemsCache.removeValue(forKey: key) }
    }

    /// Tüm StoreItems cache’ini temizler.
    func invalidateAllItems() {
        queue.async { self.itemsCache.removeAll() }
    }

    // MARK: - Mutations (invalidate / optimistic)

    /// Satın alma sonrası, ilgili item listelerini tazelemek istersen invalidation uygula.
    func didBuyStoreItem() {
        invalidateAllItems()
    }

    /// İlan silme sonrası invalidation
    func didDeleteStoreItem(id: String) {
        // Basit: hepsini invalidate et
        // (İstersen tüm cache’lerde id’yi lokalden de çıkarabilirsin)
        queue.async {
            for (k, page) in self.itemsCache {
                let filtered = page.value.filter { $0.id != id }
                self.itemsCache[k] = CachedPage(
                    value: filtered,
                    nextCursor: page.nextCursor,
                    expiry: page.expiry
                )
            }
        }
    }

    /// İlan oluşturma sonrası invalidation (veya en güncel listelerin başına ekleme)
    func didCreateStoreItem(_ newItem: StoreItem) {
        // En basit: invalidateAllItems()
        // Burada küçük bir iyileştirme: paramsız (nil,nil) key’de en başa ekle
        queue.async {
            let defaultKey = QueryKey(searchText: nil, sort: nil, gameId: nil)
            if let page = self.itemsCache[defaultKey] {
                var list = page.value
                // mevcutsa çıkar, başa ekle
                list.removeAll { $0.id == newItem.id }
                list.insert(newItem, at: 0)
                self.itemsCache[defaultKey] = CachedPage(
                    value: list,
                    nextCursor: page.nextCursor,
                    expiry: Date().addingTimeInterval(self.ttl)
                )
            }
        }
    }

    // MARK: - Public API (User Bids)

    func fetchUserBidsFirstPage(userId: String, limit: Int = 20, forceRefresh: Bool = false)
    -> AnyPublisher<(items: [BidStoreItem], nextCursor: String?), Error> {

        let key = BidsKey(userId: userId)

        if !forceRefresh, let c = queue.sync(execute: { bidsCache[key] }), !c.isExpired {
            return Just((items: c.value, nextCursor: c.nextCursor))
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingBidsFirstPage.contains(key) }) {
            if let c = queue.sync(execute: { bidsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingBidsFirstPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getUserStoreBids(
                    limit: limit,
                    bearerToken: token,
                    userId: userId
                )
                .mapError { $0 as Error }
            }
            .map { resp -> (items: [BidStoreItem], nextCursor: String?) in
                (resp.data ?? [], resp.cursor)
            }
            .handleEvents(receiveOutput: { [weak self] output in
                guard let self = self else { return }
                self.queue.async {
                    self.bidsCache[key] = CachedPage(
                        value: output.items,
                        nextCursor: output.nextCursor,
                        expiry: Date().addingTimeInterval(self.ttl)
                    )
                }
            }, receiveCompletion: { [weak self] _ in
                self?.queue.async { _ = self?.isFetchingBidsFirstPage.remove(key) }
            })
            .eraseToAnyPublisher()
    }

    func fetchUserBidsNextPage(userId: String, limit: Int = 20)
    -> AnyPublisher<(items: [BidStoreItem], nextCursor: String?), Error> {

        let key = BidsKey(userId: userId)
        let cursor = queue.sync { bidsCache[key]?.nextCursor }
        guard let cursor, !cursor.isEmpty else {
            return Fail(error: RepoError.noMorePages).eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingBidsNextPage.contains(key) }) {
            if let c = queue.sync(execute: { bidsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingBidsNextPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getUserStoreBids(
                    limit: limit,
                    bearerToken: token,
                    cursor: cursor,
                    userId: userId
                )
                .mapError { $0 as Error }
            }
            .map { [weak self] resp -> (items: [BidStoreItem], nextCursor: String?) in
                guard let self = self else { return (resp.data ?? [], resp.cursor) }

                let merged: [BidStoreItem] = self.queue.sync {
                    let existing = self.bidsCache[key]?.value ?? []
                    let combined = existing + (resp.data ?? [])
                    let deduped = Self.dedup(combined, by: \.id)
                    self.bidsCache[key] = CachedPage(
                        value: deduped,
                        nextCursor: resp.cursor,
                        expiry: Date().addingTimeInterval(self.ttl)
                    )
                    return deduped
                }
                return (items: merged, nextCursor: resp.cursor)
            }
            .handleEvents(receiveCompletion: { [weak self] _ in
                self?.queue.async { _ = self?.isFetchingBidsNextPage.remove(key) }
            })
            .eraseToAnyPublisher()
    }

    func invalidateBids(for userId: String) {
        queue.async { self.bidsCache.removeValue(forKey: BidsKey(userId: userId)) }
    }

    func invalidateAllBids() {
        queue.async { self.bidsCache.removeAll() }
    }

    // Opsiyonel: başarılı bid sonrası lokal prepend
    func didPlaceBid(_ bid: BidStoreItem, for userId: String) {
        queue.async {
            let key = BidsKey(userId: userId)
            if let page = self.bidsCache[key] {
                var list = page.value
                list.removeAll { $0.id == bid.id }
                list.insert(bid, at: 0)
                self.bidsCache[key] = CachedPage(
                    value: list,
                    nextCursor: page.nextCursor,
                    expiry: Date().addingTimeInterval(self.ttl)
                )
            }
        }
    }

    // MARK: - Helpers

    enum RepoError: LocalizedError {
        case noMorePages
        var errorDescription: String? {
            switch self {
            case .noMorePages: return "No more pages."
            }
        }
    }

    private static func dedup<T, K: Hashable>(_ items: [T], by keyPath: KeyPath<T, K>) -> [T] {
        var seen = Set<K>()
        var result: [T] = []
        result.reserveCapacity(items.count)
        for item in items {
            let key = item[keyPath: keyPath]
            if seen.insert(key).inserted {
                result.append(item)
            }
        }
        return result
    }
}
