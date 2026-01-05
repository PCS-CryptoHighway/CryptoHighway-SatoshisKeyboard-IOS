//
//  GamesRepository.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.01.2026.
//

import Combine
import Foundation

final class GamesRepository {
    static let shared = GamesRepository()
    private init() {}

    // Cache yapısı
    private struct CachedPage<Value> {
        let value: Value
        let nextCursor: String?
        let expiry: Date
        var isExpired: Bool { Date() >= expiry }
    }

    // Ayarlar
    private let ttl: TimeInterval = 60 * 30 // 5 Dakika Cache süresi
    private let queue = DispatchQueue(
        label: "GamesRepository.CacheQueue",
        qos: .userInitiated
    )

    // State
    private var cache: CachedPage<[GameModel]>?
    private var isFetchingFirstPage: Bool = false
    private var isFetchingNextPage: Bool = false

    // MARK: - Fetch Operations

    func fetchFirstPage(limit: Int = 20, forceRefresh: Bool = false)
        -> AnyPublisher<(items: [GameModel], nextCursor: String?), Error>
    {
        // 1. Cache Kontrolü
        if !forceRefresh, let c = queue.sync(execute: { cache }), !c.isExpired {
            return Just((items: c.value, nextCursor: c.nextCursor))
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        // 2. Yarış Durumu (Race Condition) Kontrolü
        if queue.sync(execute: { isFetchingFirstPage }) {
            if let c = queue.sync(execute: { cache }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { isFetchingFirstPage = true }

        // 3. API İsteği
        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                GamesService.shared.getGames(
                    limit: limit,
                    cursor: nil,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map { resp -> (items: [GameModel], nextCursor: String?) in
                (resp.data, resp.cursor)
            }
            .handleEvents(
                receiveOutput: { [weak self] output in
                    guard let self = self else { return }
                    // Cache'i güncelle
                    self.queue.async {
                        self.cache = CachedPage(
                            value: output.items,
                            nextCursor: output.nextCursor,
                            expiry: Date().addingTimeInterval(self.ttl)
                        )
                    }
                },
                receiveCompletion: { [weak self] _ in
                    self?.queue.async { self?.isFetchingFirstPage = false }
                }
            )
            .eraseToAnyPublisher()
    }

    func fetchNextPage(limit: Int = 20)
        -> AnyPublisher<(items: [GameModel], nextCursor: String?), Error>
    {
        // Cursor kontrolü
        let cursor = queue.sync { cache?.nextCursor }
        guard let cursor, !cursor.isEmpty else {
            return Fail(error: GamesRepositoryError.noMorePages)
                .eraseToAnyPublisher()
        }

        // Yarış durumu kontrolü
        if queue.sync(execute: { isFetchingNextPage }) {
            if let c = queue.sync(execute: { cache }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { isFetchingNextPage = true }

        // API İsteği
        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                GamesService.shared.getGames(
                    limit: limit,
                    cursor: cursor,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map { [weak self] resp -> (items: [GameModel], nextCursor: String?) in
                guard let self = self else { return (resp.data, resp.cursor) }

                // Yeni veriyi mevcut cache ile birleştir
                let merged: [GameModel] = self.queue.sync {
                    let existing = self.cache?.value ?? []
                    let combined = existing + resp.data
                    let dedup = Self.dedup(combined, by: \.id) // ID çakışmasını önle
                    
                    self.cache = CachedPage(
                        value: dedup,
                        nextCursor: resp.cursor,
                        expiry: Date().addingTimeInterval(self.ttl)
                    )
                    return dedup
                }
                return (items: merged, nextCursor: resp.cursor)
            }
            .handleEvents(receiveCompletion: { [weak self] _ in
                self?.queue.async { self?.isFetchingNextPage = false }
            })
            .eraseToAnyPublisher()
    }

    /// Cache'i temizler
    func invalidate() {
        queue.async {
            self.cache = nil
        }
    }

    // MARK: - Helpers

    enum GamesRepositoryError: LocalizedError {
        case noMorePages
        var errorDescription: String? {
            switch self {
            case .noMorePages: return "No more pages."
            }
        }
    }

    private static func dedup<T, K: Hashable>(
        _ items: [T],
        by keyPath: KeyPath<T, K>
    ) -> [T] {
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
