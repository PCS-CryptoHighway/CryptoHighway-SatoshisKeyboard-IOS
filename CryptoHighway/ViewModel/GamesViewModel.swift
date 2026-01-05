//
//  GamesViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.01.2026.
//

import Combine
import Foundation

final class GamesViewModel: ObservableObject {
    @Published var games: [GameModel] = []
    
    // Pagination & Loading States
    @Published var isLoadingFirstPage = false
    @Published var isLoadingMore = false
    @Published var canLoadMore = true
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Operations

    // İlk sayfayı yükle
    func loadFirstPage(forceRefresh: Bool = false, limit: Int = 20) {
        guard !isLoadingFirstPage else { return }
        errorMessage = nil
        isLoadingFirstPage = true

        GamesRepository.shared.fetchFirstPage(
            limit: limit,
            forceRefresh: forceRefresh
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self else { return }
            self.isLoadingFirstPage = false
            
            if case .failure(let err) = completion {
                let appError = ErrorMapper.toAppError(err)
                self.errorMessage = appError.localizedMessage
            }
        } receiveValue: { [weak self] output in
            guard let self else { return }
            self.games = output.items
            self.canLoadMore = (output.nextCursor?.isEmpty == false)
        }
        .store(in: &cancellables)
    }

    // Sonraki sayfayı yükle (Infinite Scroll)
    func loadMore(limit: Int = 20) {
        guard canLoadMore, !isLoadingMore else { return }
        errorMessage = nil
        isLoadingMore = true

        GamesRepository.shared.fetchNextPage(limit: limit)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingMore = false
                
                if case .failure(let err) = completion {
                    // Sayfa bitmişse hata gösterme, sadece flag kapat
                    if let repoErr = err as? GamesRepository.GamesRepositoryError,
                       case .noMorePages = repoErr
                    {
                        self.canLoadMore = false
                    } else {
                        let appError = ErrorMapper.toAppError(err)
                        self.errorMessage = appError.localizedMessage
                    }
                }
            } receiveValue: { [weak self] output in
                guard let self else { return }
                // Güvenlik amaçlı dedup (Repo'da yapılıyor ama UI katmanında garanti olsun)
                self.games = Self.dedup(self.games + output.items, by: \.id)
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }

    // Pull-to-refresh
    func refresh() {
        GamesRepository.shared.invalidate()
        loadFirstPage(forceRefresh: true)
    }

    // MARK: - Helpers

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
