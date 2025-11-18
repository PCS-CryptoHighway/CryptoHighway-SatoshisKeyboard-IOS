//
//  FriendsRepository.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.10.2025.
//

import Combine
import Foundation

final class FriendsRepository {
    static let shared = FriendsRepository()
    private init() {}

    private struct CachedPage<Value> {
        let value: Value
        let nextCursor: String?
        let expiry: Date
        var isExpired: Bool { Date() >= expiry }
    }

    private let ttl: TimeInterval = 60 * 5
    private let friendsRequestTTL: TimeInterval = 60 * 5
    private let queue = DispatchQueue(
        label: "FriendsRepository.CacheQueue",
        qos: .userInitiated
    )

    private var cache: CachedPage<[Friend]>?
    private var isFetchingFirstPage: Bool = false
    private var isFetchingNextPage: Bool = false

    //İstek Listesi
    private var requestsCache: CachedPage<[Friend]>?
    private var isFetchingFirstRequestsPage: Bool = false
    private var isFetchingNextRequestsPage: Bool = false

    func fetchFirstPage(limit: Int = 20, forceRefresh: Bool = false)
        -> AnyPublisher<(items: [Friend], nextCursor: String?), Error>
    {
        if !forceRefresh, let c = queue.sync(execute: { cache }), !c.isExpired {
            return Just((items: c.value, nextCursor: c.nextCursor))
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingFirstPage }) {
            if let c = queue.sync(execute: { cache }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { isFetchingFirstPage = true }

        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                FriendsService.shared.getListFriend(
                    limit: limit,
                    cursor: nil,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map { resp -> (items: [Friend], nextCursor: String?) in
                (resp.data, resp.cursor)
            }
            .handleEvents(
                receiveOutput: { [weak self] output in
                    guard let self = self else { return }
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
        -> AnyPublisher<(items: [Friend], nextCursor: String?), Error>
    {

        let cursor = queue.sync { cache?.nextCursor }
        guard let cursor, !cursor.isEmpty else {
            return Fail(error: FriendsRepositoryError.noMorePages)
                .eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingNextPage }) {
            if let c = queue.sync(execute: { cache }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { isFetchingNextPage = true }

        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                FriendsService.shared.getListFriend(
                    limit: limit,
                    cursor: cursor,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map { [weak self] resp -> (items: [Friend], nextCursor: String?) in
                guard let self = self else { return (resp.data, resp.cursor) }
                let merged: [Friend] = self.queue.sync {
                    let existing = self.cache?.value ?? []
                    let combined = existing + resp.data
                    let dedup = Self.dedup(combined, by: \.id)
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

    func fetchFirstRequestsPage(limit: Int = 20, forceRefresh: Bool = false)
        -> AnyPublisher<(items: [Friend], nextCursor: String?), Error>
    {
        if !forceRefresh, let c = queue.sync(execute: { requestsCache }),
            !c.isExpired
        {
            return Just((items: c.value, nextCursor: c.nextCursor))
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
        if queue.sync(execute: { isFetchingFirstRequestsPage }) {
            if let c = queue.sync(execute: { requestsCache }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }
        queue.sync {
            isFetchingFirstRequestsPage = true
        }

        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                FriendsService.shared
                    .getRequestListFriend(
                        limit: limit,
                        cursor: nil,
                        bearerToken: token
                    )
                    .mapError { $0 as Error }
            }
            .map { resp -> (items: [Friend], nextCursor: String?) in
                (resp.data, resp.cursor)
            }
            .handleEvents(
                receiveOutput: { [weak self] output in
                    guard let self = self else { return }
                    self.queue.async {
                        self.requestsCache = CachedPage(
                            value: output.items,
                            nextCursor: output.nextCursor,
                            expiry: Date().addingTimeInterval(
                                self.friendsRequestTTL
                            )
                        )
                    }
                },
                receiveCompletion: { [weak self] _ in
                    self?.queue.async {
                        self?.isFetchingFirstRequestsPage = false
                    }
                }
            )
            .eraseToAnyPublisher()
    }

    func fetchNextRequestsPage(
        limit: Int = 20
    ) -> AnyPublisher<(items: [Friend], nextCursor: String?), Error> {

        let cursor = queue.sync { requestsCache?.nextCursor }
        guard let cursor, !cursor.isEmpty else {
            return Fail(error: FriendsRepositoryError.noMorePages)
                .eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingNextRequestsPage }) {
            if let c = queue.sync(execute: { requestsCache }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { isFetchingNextRequestsPage = true }

        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                FriendsService.shared
                    .getRequestListFriend(
                        limit: limit,
                        cursor: cursor,
                        bearerToken: token
                    )
                    .mapError { $0 as Error }
            }
            .map { [weak self] resp -> (items: [Friend], nextCursor: String?) in
                guard let self = self else { return (resp.data, resp.cursor) }

                let merged: [Friend] = self.queue.sync {
                    let existing = self.requestsCache?.value ?? []
                    let combined = existing + resp.data
                    let dedup = Self.dedup(combined, by: \.id)
                    self.requestsCache = CachedPage(
                        value: dedup,
                        nextCursor: resp.cursor,
                        expiry: Date().addingTimeInterval(
                            self.friendsRequestTTL
                        )
                    )
                    return dedup
                }

                return (items: merged, nextCursor: resp.cursor)
            }
            .handleEvents(receiveCompletion: { [weak self] _ in
                self?.queue.async { self?.isFetchingNextRequestsPage = false }
            })
            .eraseToAnyPublisher()
    }

    /// Tüm cache’i temizler.
    func invalidate() {
        queue.async {
            self.cache = nil
            self.requestsCache = nil
        }
    }
    
    // MARK: - Helpers

    enum FriendsRepositoryError: LocalizedError {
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
