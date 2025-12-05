//
//  SignalRepository.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.11.2025.
//

import Combine
import Foundation

final class SignalRepository {
    static let shared = SignalRepository()
    private init() {}

    private struct Cached<Value> {
        let value: Value
        let expiry: Date
        var isExpired: Bool { Date() >= expiry }

    }

    private let signalTTL: TimeInterval = 24 * 60 * 60

    private var signalCache: [String: Cached<SignalData>] = [:]

    private let queue = DispatchQueue(
        label: "SignalRepository.CacheQueue",
        qos: .userInitiated
    )

    func fetchCurrentSignal(forceRefresh: Bool = false) -> AnyPublisher<
        SignalData, Error
    > {
        if !forceRefresh,
            let cached = queue.sync(execute: {
                signalCache["current"]
            }), !cached.isExpired
        {
            return Just(cached.value)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.getCurrentSignal(bearerToken: token)
                    .map(\.data)
                    .mapError { $0 as Error }
            }
            .handleEvents(receiveOutput: { [weak self] data in
                guard let self else { return }
                self.queue.async {
                    self.signalCache["current"] = Cached(
                        value: data,
                        expiry: Date().addingTimeInterval(self.signalTTL)
                    )
                }
            })
            .eraseToAnyPublisher()

    }

    func fetchSignalPositions(
        limit: Int,
        cursor: String? = nil,
        status: String? = "OPEN"
    ) -> AnyPublisher<SignalPositionsResponse, Error> {
        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.getSignalPositions(
                    bearerToken: token,
                    limit: limit,
                    cursor: cursor,
                    status: status
                )
                .mapError { $0 as Error }
            }
            .eraseToAnyPublisher()
    }

    func invalidateAll() {
        queue.async {
            self.signalCache.removeAll()
        }
    }

    func invalidateCurrent() {
        queue.async {
            self.signalCache.removeValue(forKey: "current")
        }
    }
}
