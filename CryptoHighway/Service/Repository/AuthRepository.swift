//
//  AuthRepository.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.11.2025.
//

import Combine
import Foundation

final class AuthRepository {
    static let shared = AuthRepository()
    private init() {}

    private struct Cached<Value> {
        let value: Value
        let expiry: Date?
        var isExpired: Bool {
            if let e = expiry { return Date() >= e } else { return false }
        }
    }

    private let userTTL: TimeInterval? = 60 * 60

    private var userCache: [String: Cached<AppUser>] = [:]

    private let queue = DispatchQueue(
        label: "AuthRepository.CacheQueue",
        qos: .userInitiated
    )

    func fetchAuthUser(userId: String, forceRefresh: Bool = false)
        -> AnyPublisher<AppUser, APIError>
    {
        if !forceRefresh,
            let cached = queue.sync(execute: { userCache[userId] }),
            !cached.isExpired
        {
            return Just(cached.value).setFailureType(to: APIError.self)
                .eraseToAnyPublisher()
        }

        // APIError tipini koruyoruz — caller (AuthViewModel.getAuthUser)
        // 401/404/timeout/5xx ayrımı yapabilsin diye. accessTokenPublisher
        // Error döndürüyorsa unknown(...) ile sarıyoruz.
        return SessionManager.shared.accessTokenPublisher
            .mapError { APIError.unknown($0) }
            .flatMap { token in
                AuthService.shared.getAuthUser(
                    userId: userId,
                    bearerToken: token
                )
                .map(\.data)
            }
            .handleEvents(receiveOutput: { [weak self] user in
                guard let self else { return }
                self.queue.async {
                    let expiry = self.userTTL.map {
                        Date().addingTimeInterval($0)
                    }
                    self.userCache[userId] = Cached(value: user, expiry: expiry)
                }
            }
            )
            .eraseToAnyPublisher()
    }

    //MARK: Invalidation
    func invalidateAll() {
        queue.sync {
            self.userCache.removeAll()
        }
    }

    func invalidateUser(userId: String) {
        queue.async { self.userCache.removeValue(forKey: userId) }
    }

}
