//
//  FriendsViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.10.2025.
//

import Foundation
import Combine

final class FriendsViewModel: ObservableObject {
    @Published var friends: [Friend] = []
    @Published var isLoadingFirstPage = false
    @Published var isLoadingMore = false
    @Published var canLoadMore = true
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    // İlk sayfa
    func loadFirstPage(forceRefresh: Bool = false, limit: Int = 20) {
        guard !isLoadingFirstPage else { return }
        errorMessage = nil
        isLoadingFirstPage = true

        FriendsRepository.shared.fetchFirstPage(limit: limit, forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingFirstPage = false
                if case .failure(let err) = completion {
                    self.errorMessage = err.localizedDescription
                }
            } receiveValue: { [weak self] output in
                guard let self else { return }
                self.friends = output.items
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }

    // Load more
    func loadMore(limit: Int = 20) {
        guard canLoadMore, !isLoadingMore else { return }
        errorMessage = nil
        isLoadingMore = true

        FriendsRepository.shared.fetchNextPage(limit: limit)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingMore = false
                if case .failure(let err) = completion {
                    if let repoErr = err as? FriendsRepository.FriendsRepositoryError,
                       case .noMorePages = repoErr {
                        self.canLoadMore = false
                    } else {
                        self.errorMessage = err.localizedDescription
                    }
                }
            } receiveValue: { [weak self] output in
                guard let self else { return }
                // Repository zaten merge+dedup yaptı; yine de güvenli kalalım:
                self.friends = Self.dedup(self.friends + output.items, by: \.id)
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }

    // Pull-to-refresh vs.
    func refresh() {
        FriendsRepository.shared.invalidate()
        loadFirstPage(forceRefresh: true)
    }

    // Optimistic local opsiyonlar (UI güncellemesi için)
    func removeFriendLocally(id: String) {
        friends.removeAll { $0.id == id }
    }

    func prependFriendLocally(_ friend: Friend) {
        friends.removeAll { $0.id == friend.id }
        friends.insert(friend, at: 0)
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
