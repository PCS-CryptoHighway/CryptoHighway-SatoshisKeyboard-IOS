// CryptoHighway/Service/Repository/UserRepository.swift
import Foundation
import Combine

final class UserRepository {
    static let shared = UserRepository()
    private init (){}

    private struct Cached<Value>{
        let value: Value
        let expiry: Date
        var isExpired: Bool { Date() >= expiry }
    }

    // TTL'ler
    private let walletTTL: TimeInterval = 60*5
    private let itemsTTL: TimeInterval = 60*5

    // In-memory Cache
    private var walletCache: [String: Cached<UserWallet>] = [:]
    private var itemsCache: [String: Cached<[UserItem]>] = [:]

    // Thread-safety için hafif bir sıra
    private let queue = DispatchQueue(label: "UserRepository.CacheQueue", qos: .userInitiated)

    // MARK: - Public API

    // MARK: Fetch User Wallet
    func fetchUserWallet(userId: String, forceRefresh: Bool = false)-> AnyPublisher<UserWallet, Error>{
        let cached: Cached<UserWallet>? = queue.sync { walletCache[userId] }
        
        let network = SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                UserService.shared.getUserWallet(userId: userId, bearerToken: token)
                    .map(\.data)
                    .mapError { $0 as Error }
            }
            .handleEvents(receiveOutput: { [weak self] wallet in
                guard let self else {return }
                self.queue.async {
                    self.walletCache[userId] = Cached(value: wallet, expiry: Date().addingTimeInterval(self.walletTTL))
                }
            })
        
        if let cached {
            return Just(cached.value)
                .setFailureType(to: Error.self)
                .append(network)
                .eraseToAnyPublisher()
        }
        
        return network.eraseToAnyPublisher()
    }

    // MARK: Fetch User Items (first page: limit=20, cursor=nil)
    func fetchUserItemsFirstPage(userId: String, limit: Int = 20, forceRefresh: Bool = false) -> AnyPublisher<[UserItem], Error> {
        if !forceRefresh, let cached = queue.sync(execute: { itemsCache[userId] }), !cached.isExpired {
            return Just(cached.value).setFailureType(to: Error.self).eraseToAnyPublisher()
        }

        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                UserService.shared.getUserItems(userId: userId, bearerToken: token, limit: limit, cursor: nil)
                    .map(\.data)
                    .mapError { $0 as Error }
            }
            .handleEvents(receiveOutput: { [weak self] items in
                guard let self = self else { return }
                self.queue.async {
                    self.itemsCache[userId] = Cached(value: items, expiry: Date().addingTimeInterval(self.itemsTTL))
                }
            })
            .eraseToAnyPublisher()
    }

    // MARK: - Invalidation

    func invalidateAll() {
        queue.async {
            self.walletCache.removeAll()
            self.itemsCache.removeAll()
        }
    }

    func invalidateUser(userId: String) {
        queue.async {
            self.walletCache.removeValue(forKey: userId)
            self.itemsCache.removeValue(forKey: userId)
        }
    }
}
