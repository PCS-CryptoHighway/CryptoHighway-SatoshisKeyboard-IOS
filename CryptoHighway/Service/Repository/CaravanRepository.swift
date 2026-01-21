//
//  CaravanRepository.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 23.10.2025.
//

import Combine
import Foundation

final class CaravanRepository {
    static let shared = CaravanRepository()
    private init() {}

    private struct CachedPage<Value> {
        let value: Value
        let nextCursor: String?
        let expiry: Date
        var isExpired: Bool { Date() >= expiry }
    }

    private let ttl: TimeInterval = 5 * 60
    private let queue = DispatchQueue(
        label: "CaravanRepository.CacheQueue",
        qos: .userInitiated
    )

    private var cache: CachedPage<[CaravanItem]>?
    private var isFetchingFirstPage = false
    private var isFetchingNextPage = false

    ///İlk sayfayı getirir. Cache geçirliyse cache döner.
    func fetchFirstPage(limit: Int = 20, forceRefresh: Bool = false)
        -> AnyPublisher<(items: [CaravanItem], nextCursor: String?), Error>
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

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                CaravanService.shared.getCurrentCaravanRotation(
                    limit: limit,
                    cursor: nil,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map { resp -> (items: [CaravanItem], nextCursor: String?) in
                (resp.data ?? [], resp.cursor)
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

    /// Sonraki sayfayı getirir ve mevcut cache ile birleştirir.
    func fetchNextPage(limit: Int = 10)
        -> AnyPublisher<(items: [CaravanItem], nextCursor: String?), Error>
    {

        let cursor = queue.sync { cache?.nextCursor }
        guard let cursor, !cursor.isEmpty else {
            return Fail(error: CaravanRepositoryError.noMorePages)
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

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                CaravanService.shared.getCurrentCaravanRotation(
                    limit: limit,
                    cursor: cursor,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map {
                [weak self] resp -> (items: [CaravanItem], nextCursor: String?)
                in
                guard let self = self else {
                    return (resp.data ?? [], resp.cursor)
                }

                let merged: [CaravanItem] = self.queue.sync {
                    let existing = self.cache?.value ?? []
                    let combined = existing + (resp.data ?? [])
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

    /// Cache’i temizle.
    func invalidate() {
        queue.async { self.cache = nil }
    }

    func verifyPurchase(caravanItemId: String, transactionId: String)
        -> AnyPublisher<CaravanItemPurchaseResponse, Error>
    {
        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                CaravanService.shared.verifyPurchase(
                    caravanItemId: caravanItemId,
                    transactionId: transactionId,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .eraseToAnyPublisher()
    }

    // MARK: - Helpers

    enum CaravanRepositoryError: LocalizedError {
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
