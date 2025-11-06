//
//  FavoritesRepository.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.11.2025.
//

import Combine
import Foundation

final class FavoritesRepository {
    static let shared = FavoritesRepository()
    private init() {}

    private let service = FavoritesService.shared

    private var cached: [FavoritesCoin] = []
    private var lastFetchAt: Date?
    private let ttl: TimeInterval = 15 * 60

    private var cancellables = Set<AnyCancellable>()

    private func isCacheValid() -> Bool {
        guard let last = lastFetchAt else { return false }
        return Date().timeIntervalSince(last) < ttl
    }

    func getCachedFavorites(forceRefresh: Bool = false) -> [FavoritesCoin]? {
        guard !forceRefresh, isCacheValid() else { return nil }
        return cached
    }

    func fetchFavorites(bearerToken: String) -> AnyPublisher<
        [FavoritesCoin], APIError
    > {
        service.getFavorites(bearerToken: bearerToken)
            .map { $0.data }
            .handleEvents(receiveOutput: { [weak self] list in
                self?.cached = list
                self?.lastFetchAt = Date()
            })
            .eraseToAnyPublisher()
    }

    // MARK: - Mutations
    func addFavorite(coin: String, bearerToken: String) -> AnyPublisher<
        FavoritesCoin, APIError
    > {
        service.addFavorites(coin: coin, bearerToken: bearerToken)
            .map { $0.data }
            .handleEvents(receiveOutput: { [weak self] item in
                guard let self else { return }
                // cache’e yoksa ekle
                if !self.cached.contains(where: { $0.coin == item.coin }) {
                    self.cached.append(item)
                }
                self.lastFetchAt = Date()
            })
            .eraseToAnyPublisher()
    }

    func deleteFavorite(coin: String, bearerToken: String) -> AnyPublisher<
        Void, APIError
    > {
        service.deleteFavorites(coin: coin, bearerToken: bearerToken)
            .map { _ in () }
            .handleEvents(receiveOutput: { [weak self] in
                guard let self else { return }
                self.cached.removeAll { $0.coin == coin }
                self.lastFetchAt = Date()
            })
            .eraseToAnyPublisher()
    }

    // MARK: - Read helpers
    func isFavorite(_ coin: String) -> Bool {
        return cached.contains(where: { $0.coin == coin })
    }

    // MARK: - Testing / Utilities
    func clearCache() {
        cached.removeAll()
        lastFetchAt = nil
    }
}
