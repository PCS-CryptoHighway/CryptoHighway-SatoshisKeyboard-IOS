import Foundation
import Combine

final class LeaderBoardViewModel: ObservableObject {
    @Published var items: [LeaderBoardData] = []
    @Published var isLoadingFirstPage = false
    @Published var isLoadingMore = false
    @Published var canLoadMore = true
    @Published var errorMessage: String?
    
    private var title: String = "market"  // Default
    private var queries: [String]? = nil
    private var cancellables = Set<AnyCancellable>()

    init() {
        subscribeToGameActions()
    }

    /// 2026-05-02 — Position close/realize sonrası leaderboard cache 5dk TTL
    /// içinde bayat kalıyordu (sıralama eski). `gameActionPerformed`
    /// notification'ı her game action'da yayınlanır (PositionsViewModel
    /// closePosition, harvest, vb.) → cache invalidate + refresh.
    private func subscribeToGameActions() {
        NotificationCenter.default.publisher(for: .gameActionPerformed)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                LeaderBoardRepository.shared.invalidate(title: self.title, queries: self.queries)
                self.loadFirstPage(forceRefresh: true)
            }
            .store(in: &cancellables)
    }

    // MARK: - Public API
    
    /// Filtreleri dışarıdan ver; otomatik yeniler
    func setFilters(title: String, queries: [String]?) {
        self.title = title
        self.queries = queries
        refresh()
    }
    
    /// İlk sayfa
    func loadFirstPage(forceRefresh: Bool = false, limit: Int = 20) {
        guard !isLoadingFirstPage else { return }
        errorMessage = nil
        isLoadingFirstPage = true
        
        LeaderBoardRepository.shared.fetchFirstPage(title: title, limit: limit, queries: queries, forceRefresh: forceRefresh)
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
                self.items = output.items
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }
    
    /// Sonraki sayfa
    func loadMore(limit: Int = 20) {
        guard canLoadMore, !isLoadingMore else { return }
        errorMessage = nil
        isLoadingMore = true
        
        LeaderBoardRepository.shared.fetchNextPage(title: title, limit: limit, queries: queries)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingMore = false
                if case .failure(let err) = completion {
                    if let repoErr = err as? LeaderBoardRepository.LeaderBoardRepositoryError,
                       case .noMorePages = repoErr {
                        self.canLoadMore = false
                    } else {
                        let appError = ErrorMapper.toAppError(err)
                        self.errorMessage = appError.localizedMessage
                    }
                }
            } receiveValue: { [weak self] output in
                guard let self else { return }
                // Repo zaten merge+dedup yaptı; yine de güvenli kalalım:
                self.items = Self.dedup(self.items + output.items, by: \.id)
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }
    
    /// Pull-to-refresh vb.
    func refresh(limit: Int = 20) {
        LeaderBoardRepository.shared.invalidate(title: title, queries: queries)
        loadFirstPage(forceRefresh: true, limit: limit)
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
