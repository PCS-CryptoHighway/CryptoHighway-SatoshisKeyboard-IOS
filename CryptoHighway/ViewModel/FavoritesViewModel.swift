//
//  FavoritesViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.11.2025.
//

import Foundation
import Combine

@MainActor
final class FavoritesViewModel: ObservableObject {

    // MARK: - State
    @Published var favorites: [FavoritesCoin] = []
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    @Published var isMutating: Bool = false

    // Aynı coin için tekrarlı istekleri engellemek için
    private var mutatingCoins = Set<String>()

    // MARK: - Deps
    private let repo = FavoritesRepository.shared
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Read
    func isFavorite(_ coin: String) -> Bool {
        favorites.contains(where: { $0.coin == coin })
    }

    // MARK: - Load
    func refreshFavorites(forceRefresh: Bool = false, onSuccess: (() -> Void)? = nil) {
        errorMessage = nil

        // 1) Cache
        if let cached = repo.getCachedFavorites(forceRefresh: forceRefresh) {
            self.favorites = cached
            onSuccess?()
            return
        }

        // 2) Network
        isLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [repo] token in
                repo.fetchFavorites(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.errorMessage = appError.localizedMessage
                } else {
                    onSuccess?()
                }
            } receiveValue: { [weak self] list in
                self?.favorites = list
            }
            .store(in: &cancellables)
    }

    // MARK: - Mutations
    func addFavorite(coin: String, onSuccess: (() -> Void)? = nil) {
        guard !mutatingCoins.contains(coin) else { return }
        mutatingCoins.insert(coin)
        isMutating = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [repo] token in
                repo.addFavorite(coin: coin, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isMutating = false
                self.mutatingCoins.remove(coin)
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.errorMessage = appError.localizedMessage
                } else {
                    onSuccess?()
                }
            } receiveValue: { [weak self] added in
                guard let self else { return }
                if !self.favorites.contains(where: { $0.coin == added.coin }) {
                    self.favorites.append(added)
                }
            }
            .store(in: &cancellables)
    }

    func removeFavorite(coin: String, onSuccess: (() -> Void)? = nil) {
        guard !mutatingCoins.contains(coin) else { return }
        mutatingCoins.insert(coin)
        isMutating = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [repo] token in
                repo.deleteFavorite(coin: coin, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isMutating = false
                self.mutatingCoins.remove(coin)
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.errorMessage = appError.localizedMessage
                } else {
                    onSuccess?()
                }
            } receiveValue: { [weak self] in
                self?.favorites.removeAll { $0.coin == coin }
            }
            .store(in: &cancellables)
    }

    func toggleFavorite(coin: String) {
        if isFavorite(coin) {
            removeFavorite(coin: coin)
        } else {
            addFavorite(coin: coin)
        }
    }

    // MARK: - Lifecycle
    nonisolated func cancelAllRequests() {
        Task { @MainActor [weak self] in
            self?.cancellables.forEach { $0.cancel() }
            self?.cancellables.removeAll()
        }
    }

    deinit {
        cancelAllRequests()
    }
}
