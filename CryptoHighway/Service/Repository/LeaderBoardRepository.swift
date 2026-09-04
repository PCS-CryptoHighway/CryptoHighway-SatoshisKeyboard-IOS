import Foundation
import Combine

final class LeaderBoardRepository {
    static let shared = LeaderBoardRepository()
    private init () {}
    
    // MARK: - Cache Model
    private struct CachedPage<Value> {
        let value: Value
        let nextCursor: String?
        let expiry: Date
        /// F25.6 — ilk sayfanın "üstündeki insan" özeti; sonraki sayfalar korur.
        var me: LeaderBoardMe? = nil
        var isExpired: Bool { Date() >= expiry }
    }
    
    // MARK: - Config
    private let ttl: TimeInterval = 60 * 5
    private let queue = DispatchQueue(label: "LeaderBoardRepository.CacheQueue", qos: .userInitiated)
    
    // MARK: - State
    /// queryKey -> CachedPage
    private var cache: [String: CachedPage<[LeaderBoardData]>] = [:]
    private var isFetchingFirstPageKeys: Set<String> = []
    private var isFetchingNextPageKeys: Set<String> = []
    
    // MARK: - Public API
    /// İlk sayfa (forceRefresh mevcut cachi yok sayar)
    func fetchFirstPage(
        title: String,
        limit: Int = 20,
        queries: [String]?,
        forceRefresh: Bool = false
    ) -> AnyPublisher<(items: [LeaderBoardData], nextCursor: String?, me: LeaderBoardMe?), Error> {
        let key = Self.buildQueryKey(title: title, queries: queries)

        // Cache varsa ve tazeyse
        if !forceRefresh, let c = queue.sync(execute: { cache[key] }), !c.isExpired {
            return Just((items: c.value, nextCursor: c.nextCursor, me: c.me))
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        // Aynı anda birden fazla ilk sayfa isteğini engelle
        if queue.sync(execute: { isFetchingFirstPageKeys.contains(key) }) {
            if let c = queue.sync(execute: { cache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor, me: c.me))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingFirstPageKeys.insert(key) }

        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                LeaderBoardsService.shared.getLeaderBoard(
                    title: title,
                    limit: limit,
                    cursor: nil,
                    queries: queries,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map { [weak self] resp -> (items: [LeaderBoardData], nextCursor: String?, me: LeaderBoardMe?) in
                guard let self else { return (resp.data, resp.cursor, resp.me) }
                self.queue.async {
                    self.cache[key] = CachedPage(
                        value: resp.data,
                        nextCursor: resp.cursor,
                        expiry: Date().addingTimeInterval(self.ttl),
                        me: resp.me
                    )
                }
                return (resp.data, resp.cursor, resp.me)
            }
            .handleEvents(receiveCompletion: { [weak self] _ in
                self?.queue.async { self?.isFetchingFirstPageKeys.remove(key) }
            })
            .eraseToAnyPublisher()
    }
    
    /// Sonraki sayfa
    func fetchNextPage(
        title: String,
        limit: Int = 20,
        queries: [String]?
    ) -> AnyPublisher<(items: [LeaderBoardData], nextCursor: String?), Error> {
        let key = Self.buildQueryKey(title: title, queries: queries)
        
        let cursor = queue.sync { cache[key]?.nextCursor }
        guard let cursor, !cursor.isEmpty else {
            return Fail(error: LeaderBoardRepositoryError.noMorePages).eraseToAnyPublisher()
        }
        
        // Aynı anda birden fazla next-page isteğini engelle
        if queue.sync(execute: { isFetchingNextPageKeys.contains(key) }) {
            if let c = queue.sync(execute: { cache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }
        
        queue.sync { _ = isFetchingNextPageKeys.insert(key) }
        
        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                LeaderBoardsService.shared.getLeaderBoard(
                    title: title,
                    limit: limit,
                    cursor: cursor,
                    queries: queries,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map { [weak self] resp -> (items: [LeaderBoardData], nextCursor: String?) in
                guard let self else { return (resp.data, resp.cursor) }
                
                let merged: [LeaderBoardData] = self.queue.sync {
                    let existing = self.cache[key]?.value ?? []
                    let combined = existing + resp.data
                    let deduped = Self.dedup(combined, by: \.id)
                    self.cache[key] = CachedPage(
                        value: deduped,
                        nextCursor: resp.cursor,
                        expiry: Date().addingTimeInterval(self.ttl),
                        me: self.cache[key]?.me // F25.6: ilk sayfanın özeti sayfalarken korunur
                    )
                    return deduped
                }
                return (items: merged, nextCursor: resp.cursor)
            }
            .handleEvents(receiveCompletion: { [weak self] _ in
                self?.queue.async { self?.isFetchingNextPageKeys.remove(key) }
            })
            .eraseToAnyPublisher()
    }
    
    /// Belirli query set’i için cache temizle
    func invalidate(title: String, queries: [String]?) {
        let key = Self.buildQueryKey(title: title, queries: queries)
        queue.async { self.cache[key] = nil }
    }
    
    /// Tüm cache’i temizle
    func invalidateAll() {
        queue.async {
            self.cache.removeAll()
            self.isFetchingFirstPageKeys.removeAll()
            self.isFetchingNextPageKeys.removeAll()
        }
    }
    
    // MARK: - Helpers
    enum LeaderBoardRepositoryError: LocalizedError {
        case noMorePages
        var errorDescription: String? {
            switch self {
            case .noMorePages: return "No more pages."
            }
        }
    }
    
    private static func buildQueryKey(title: String, queries: [String]?) -> String {
        // Title'ı da key'e dahil et
        let cleaned = (queries ?? [])
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .sorted()
        let queryPart = cleaned.isEmpty ? "__none__" : cleaned.joined(separator: "&")
        return "\(title)|\(queryPart)"
    }
    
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
