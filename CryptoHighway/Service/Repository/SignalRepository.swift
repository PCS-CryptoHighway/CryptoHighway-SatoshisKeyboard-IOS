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

    /// #279: 24 saatten 5 dakikaya. Sinyal değişince sunucu `signal:update` dürtüsü
    /// basar (WS) ve ViewModel önbelleği düşürür; bu süre yalnız dürtünün KAÇTIĞI
    /// durumun (WS kopuk, arka plan) üst sınırıdır. 5 dk = LeaderBoard/Friends
    /// depolarının emsali. 24 saat bir güne kadar eski kart demekti.
    static let signalTTL: TimeInterval = 5 * 60
    private var signalTTL: TimeInterval { Self.signalTTL }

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
