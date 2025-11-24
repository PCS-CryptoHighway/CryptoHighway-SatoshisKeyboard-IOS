//
//  CaravanViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 24.09.2025.
//

import Foundation
import Combine

final class CaravanViewModel: ObservableObject {
    @Published var items: [CaravanItem] = []
    @Published var nextCursor: String? = nil

    @Published var isLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    @Published var errorMessage: String? = nil
    @Published var canLoadMore: Bool = true

    private var cancellables = Set<AnyCancellable>()

    // İlk sayfa
    func getCurrentCaravanRotation(forceRefresh: Bool = false, limit: Int = 10) {
        guard !isLoading else { return }
        errorMessage = nil
        isLoading = true

        CaravanRepository.shared.fetchFirstPage(limit: limit, forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.errorMessage = appError.localizedMessage
                }
            } receiveValue: { [weak self] output in
                guard let self else { return }
                self.items = output.items
                self.nextCursor = output.nextCursor
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }

    // Sonraki sayfa
    func loadMoreCaravanRotation(limit: Int = 10) {
        guard canLoadMore, !isLoadingMore else { return }
        errorMessage = nil
        isLoadingMore = true

        CaravanRepository.shared.fetchNextPage(limit: limit)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingMore = false
                if case .failure(let err) = completion {
                    if let repoErr = err as? CaravanRepository.CaravanRepositoryError,
                       case .noMorePages = repoErr {
                        self.canLoadMore = false
                    } else {
                        let appError = ErrorMapper.toAppError(err)
                        self.errorMessage = appError.localizedMessage
                    }
                }
            } receiveValue: { [weak self] output in
                guard let self else { return }
                // Repo zaten merge+dedup yaptı; yine de güvenli kalsın:
                self.items = Self.dedup(self.items + output.items, by: \.id)
                self.nextCursor = output.nextCursor
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }

    // Pull-to-refresh veya zorunlu yenileme
    func refresh() {
        CaravanRepository.shared.invalidate()
        getCurrentCaravanRotation(forceRefresh: true)
    }

    // MARK: - Helpers

    private static func dedup<T, K: Hashable>(_ items: [T], by keyPath: KeyPath<T, K>) -> [T] {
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
