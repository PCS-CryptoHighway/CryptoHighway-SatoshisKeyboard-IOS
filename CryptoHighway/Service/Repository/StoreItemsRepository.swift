//
//  StoreItemsRepository.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 23.10.2025.
//

import Combine
import Foundation

final class StoreItemsRepository {
    static let shared = StoreItemsRepository()
    private init() {}

    // MARK: - Types

    /// Liste cache’ini arama/sıralama parametrelerine göre ayırmak için key
    struct QueryKey: Hashable {
        let searchText: String?
        let sort: String?  // "asc" | "desc" | nil
        let gameId: String?

        func normalizedSortForService() -> String? {
            guard let sort, !sort.isEmpty else { return nil }
            return sort  // service zaten "price:\(sort)" yapıyor
        }
    }

    /// Genel paged cache yapısı
    private struct CachedPage<Value> {
        let value: Value
        let nextCursor: String?
        let expiry: Date
        var isExpired: Bool { Date() >= expiry }
    }

    // MARK: - Settings & State

    private let ttl: TimeInterval = 60 * 5
    private let queue = DispatchQueue(
        label: "StoreItemsRepository.CacheQueue",
        qos: .userInitiated
    )

    // Store Items cache (parametreye göre ayrı tutulur)
    private var itemsCache: [QueryKey: CachedPage<[StoreItem]>] = [:]
    private var isFetchingFirstPage: Set<QueryKey> = []
    private var isFetchingNextPage: Set<QueryKey> = []

    // User Bids cache (tek akış: kullanıcıya göre)
    private struct BidsKey: Hashable { let userId: String }
    private var bidsCache: [BidsKey: CachedPage<[BidStoreItem]>] = [:]
    private var isFetchingBidsFirstPage: Set<BidsKey> = []
    private var isFetchingBidsNextPage: Set<BidsKey> = []

    //MARK: User Store Items cache
    private struct UserItemsKey: Hashable { let userId: String }
    private var userItemsCache: [UserItemsKey: CachedPage<[UserStoreItem]>] =
        [:]
    private var isFetchingUserItemsFirstPage: Set<UserItemsKey> = []
    private var isFetchingUserItemsNextPage: Set<UserItemsKey> = []
    
    //MARK: User Store Items Bids cache (ilanlarıma gelen teklifler)
    private struct UserItemsBidsKey: Hashable { let userId: String }
    private var userItemsBidsCache: [UserItemsBidsKey: CachedPage<[BidStoreItem]>] = [:]
    private var isFetchingUserItemsBidsFirstPage: Set<UserItemsBidsKey> = []
    private var isFetchingUserItemsBidsNextPage: Set<UserItemsBidsKey> = []
    
    //MARK: User Store Bids cache (kullanıcının "store/bids" endpoint'inden dönen UserStoreItem'ları)
    private struct UserStoreBidsKey: Hashable { let userId: String }
    private var userStoreBidsCache: [UserStoreBidsKey: CachedPage<[UserStoreBids]>] = [:]
    private var isFetchingUserStoreBidsFirstPage: Set<UserStoreBidsKey> = []
    private var isFetchingUserStoreBidsNextPage: Set<UserStoreBidsKey> = []
    
    // MARK: - Public API (User Store Bids)  (/users/{id}/store/bids)

    func fetchUserStoreBidsFirstPage(
        userId: String,
        limit: Int = 20,
        forceRefresh: Bool = false
    ) -> AnyPublisher<(items: [UserStoreBids], nextCursor: String?), Error> {

        let key = UserStoreBidsKey(userId: userId)

        if !forceRefresh, let c = queue.sync(execute: { userStoreBidsCache[key] }),
           !c.isExpired {
            return Just((items: c.value, nextCursor: c.nextCursor))
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingUserStoreBidsFirstPage.contains(key) }) {
            if let c = queue.sync(execute: { userStoreBidsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingUserStoreBidsFirstPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getUserStoreBids(
                    userId: userId,
                    limit: limit,
                    cursor: nil,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map { resp -> (items: [UserStoreBids], nextCursor: String?) in
                (resp.data, resp.cursor)
            }
            .handleEvents(
                receiveOutput: { [weak self] output in
                    guard let self = self else { return }
                    self.queue.async {
                        self.userStoreBidsCache[key] = CachedPage(
                            value: output.items,
                            nextCursor: output.nextCursor,
                            expiry: Date().addingTimeInterval(self.ttl)
                        )
                    }
                },
                receiveCompletion: { [weak self] _ in
                    self?.queue.async {
                        _ = self?.isFetchingUserStoreBidsFirstPage.remove(key)
                    }
                }
            )
            .eraseToAnyPublisher()
    }

    func fetchUserStoreBidsNextPage(
        userId: String,
        limit: Int = 20
    ) -> AnyPublisher<(items: [UserStoreBids], nextCursor: String?), Error> {

        let key = UserStoreBidsKey(userId: userId)
        let cursor = queue.sync { userStoreBidsCache[key]?.nextCursor }

        guard let cursor, !cursor.isEmpty else {
            return Fail(error: RepoError.noMorePages).eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingUserStoreBidsNextPage.contains(key) }) {
            if let c = queue.sync(execute: { userStoreBidsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingUserStoreBidsNextPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getUserStoreBids(
                    userId: userId,
                    limit: limit,
                    cursor: cursor,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map { [weak self] resp -> (items: [UserStoreBids], nextCursor: String?) in
                guard let self = self else {
                    return (resp.data, resp.cursor)
                }

                let merged: [UserStoreBids] = self.queue.sync {
                    let existing = self.userStoreBidsCache[key]?.value ?? []
                    let combined = existing + resp.data
                    let deduped = Self.dedup(combined, by: \.id)
                    self.userStoreBidsCache[key] = CachedPage(
                        value: deduped,
                        nextCursor: resp.cursor,
                        expiry: Date().addingTimeInterval(self.ttl)
                    )
                    return deduped
                }
                return (items: merged, nextCursor: resp.cursor)
            }
            .handleEvents(receiveCompletion: { [weak self] _ in
                self?.queue.async {
                    _ = self?.isFetchingUserStoreBidsNextPage.remove(key)
                }
            })
            .eraseToAnyPublisher()
    }

    func invalidateUserStoreBids(for userId: String) {
        queue.async {
            self.userStoreBidsCache.removeValue(forKey: UserStoreBidsKey(userId: userId))
        }
    }

    func invalidateAllUserStoreBids() {
        queue.async {
            self.userStoreBidsCache.removeAll()
        }
    }


    
    
    // MARK: - Public API (User Store Items Bids)

    func fetchUserStoreItemsBidsFirstPage(
        userId: String,
        limit: Int = 20,
        forceRefresh: Bool = false
    ) -> AnyPublisher<(items: [BidStoreItem], nextCursor: String?), Error> {

        let key = UserItemsBidsKey(userId: userId)

        if !forceRefresh, let c = queue.sync(execute: { userItemsBidsCache[key] }),
           !c.isExpired {
            return Just((items: c.value, nextCursor: c.nextCursor))
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingUserItemsBidsFirstPage.contains(key) }) {
            if let c = queue.sync(execute: { userItemsBidsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingUserItemsBidsFirstPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getUserStoreItemsBids(
                    userId: userId,
                    limit: limit,
                    cursor: nil,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map { resp -> (items: [BidStoreItem], nextCursor: String?) in
                (resp.data, resp.cursor)
            }
            .handleEvents(
                receiveOutput: { [weak self] output in
                    guard let self = self else { return }
                    self.queue.async {
                        self.userItemsBidsCache[key] = CachedPage(
                            value: output.items,
                            nextCursor: output.nextCursor,
                            expiry: Date().addingTimeInterval(self.ttl)
                        )
                    }
                },
                receiveCompletion: { [weak self] _ in
                    self?.queue.async {
                        _ = self?.isFetchingUserItemsBidsFirstPage.remove(key)
                    }
                }
            )
            .eraseToAnyPublisher()
    }
    
    func fetchUserStoreItemsBidsNextPage(
        userId: String,
        limit: Int = 20
    ) -> AnyPublisher<(items: [BidStoreItem], nextCursor: String?), Error> {

        let key = UserItemsBidsKey(userId: userId)
        let cursor = queue.sync { userItemsBidsCache[key]?.nextCursor }

        guard let cursor, !cursor.isEmpty else {
            return Fail(error: RepoError.noMorePages).eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingUserItemsBidsNextPage.contains(key) }) {
            if let c = queue.sync(execute: { userItemsBidsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingUserItemsBidsNextPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getUserStoreItemsBids(
                    userId: userId,
                    limit: limit,
                    cursor: cursor,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map { [weak self] resp -> (items: [BidStoreItem], nextCursor: String?) in
                guard let self = self else {
                    return (resp.data, resp.cursor)
                }

                let merged: [BidStoreItem] = self.queue.sync {
                    let existing = self.userItemsBidsCache[key]?.value ?? []
                    let combined = existing + resp.data
                    let deduped = Self.dedup(combined, by: \.id)
                    self.userItemsBidsCache[key] = CachedPage(
                        value: deduped,
                        nextCursor: resp.cursor,
                        expiry: Date().addingTimeInterval(self.ttl)
                    )
                    return deduped
                }
                return (items: merged, nextCursor: resp.cursor)
            }
            .handleEvents(receiveCompletion: { [weak self] _ in
                self?.queue.async {
                    _ = self?.isFetchingUserItemsBidsNextPage.remove(key)
                }
            })
            .eraseToAnyPublisher()
    }
    
    func invalidateUserItemsBids(for userId: String) {
        queue.async {
            self.userItemsBidsCache.removeValue(forKey: UserItemsBidsKey(userId: userId))
        }
    }

    func invalidateAllUserItemsBids() {
        queue.async {
            self.userItemsBidsCache.removeAll()
        }
    }

    

    // MARK: - Public API (User Store Items)

    func fetchUserStoreItemsFirstPage(
        userId: String,
        limit: Int = 20,
        forceRefresh: Bool = false
    ) -> AnyPublisher<(items: [UserStoreItem], nextCursor: String?), Error> {

        let key = UserItemsKey(userId: userId)

        if !forceRefresh, let c = queue.sync(execute: { userItemsCache[key] }),
            !c.isExpired
        {
            return Just((items: c.value, nextCursor: c.nextCursor))
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingUserItemsFirstPage.contains(key) }) {
            if let c = queue.sync(execute: { userItemsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingUserItemsFirstPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getUserStoreItems(
                    userId: userId,
                    limit: limit,
                    cursor: nil,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map { resp -> (items: [UserStoreItem], nextCursor: String?) in
                (resp.data, resp.cursor)
            }
            .handleEvents(
                receiveOutput: { [weak self] output in
                    guard let self = self else { return }
                    self.queue.async {
                        self.userItemsCache[key] = CachedPage(
                            value: output.items,
                            nextCursor: output.nextCursor,
                            expiry: Date().addingTimeInterval(self.ttl)
                        )
                    }
                },
                receiveCompletion: { [weak self] _ in
                    self?.queue.async {
                        _ = self?.isFetchingUserItemsFirstPage.remove(key)
                    }
                }
            )
            .eraseToAnyPublisher()
    }

    func fetchUserStoreItemsNextPage(
        userId: String,
        limit: Int = 20
    ) -> AnyPublisher<(items: [UserStoreItem], nextCursor: String?), Error> {

        let key = UserItemsKey(userId: userId)
        let cursor = queue.sync { userItemsCache[key]?.nextCursor }

        guard let cursor, !cursor.isEmpty else {
            return Fail(error: RepoError.noMorePages).eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingUserItemsNextPage.contains(key) }) {
            if let c = queue.sync(execute: { userItemsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingUserItemsNextPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getUserStoreItems(
                    userId: userId,
                    limit: limit,
                    cursor: cursor,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .map {
                [weak self] resp -> (
                    items: [UserStoreItem], nextCursor: String?
                ) in
                guard let self = self else { return (resp.data, resp.cursor) }

                let merged: [UserStoreItem] = self.queue.sync {
                    let existing = self.userItemsCache[key]?.value ?? []
                    let combined = existing + resp.data
                    let deduped = Self.dedup(combined, by: \.id)
                    self.userItemsCache[key] = CachedPage(
                        value: deduped,
                        nextCursor: resp.cursor,
                        expiry: Date().addingTimeInterval(self.ttl)
                    )
                    return deduped
                }
                return (items: merged, nextCursor: resp.cursor)
            }
            .handleEvents(receiveRequest:  { [weak self] _ in
                self?.queue.async {
                    _ = self?.isFetchingUserItemsNextPage.remove(key)
                }
            })
            .eraseToAnyPublisher()
    }

    func invalidateUserItems(for userId: String) {
        queue.async {
            self.userItemsCache.removeValue(
                forKey: UserItemsKey(userId: userId)
            )
        }
    }

    func invalidateAllUserItems() {
        queue.async {
            self.userItemsCache.removeAll()
        }
    }

    // MARK: - Public API (Store Items)

    /// İlk sayfayı getirir; cache geçerliyse cache döner.
    func fetchStoreItemsFirstPage(
        limit: Int = 10,
        key: QueryKey,
        forceRefresh: Bool = false
    )
        -> AnyPublisher<(items: [StoreItem], nextCursor: String?), Error>
    {

        if !forceRefresh, let c = queue.sync(execute: { itemsCache[key] }),
            !c.isExpired
        {
            return Just((items: c.value, nextCursor: c.nextCursor))
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingFirstPage.contains(key) }) {
            // Zaten bir first page isteği varsa mevcut cache’i döndür.
            if let c = queue.sync(execute: { itemsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingFirstPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getStoreItems(
                    limit: limit,
                    bearerToken: token,
                    cursor: nil,
                    searchText: key.searchText,
                    sort: key.normalizedSortForService(),
                    gameId: key.gameId
                )
                .mapError { $0 as Error }
            }
            .map { resp -> (items: [StoreItem], nextCursor: String?) in
                (resp.data ?? [], resp.cursor)
            }
            .handleEvents(
                receiveOutput: { [weak self] output in
                    guard let self = self else { return }
                    self.queue.async {
                        self.itemsCache[key] = CachedPage(
                            value: output.items,
                            nextCursor: output.nextCursor,
                            expiry: Date().addingTimeInterval(self.ttl)
                        )
                    }
                },
                receiveCompletion: { [weak self] _ in
                    self?.queue.async {
                        _ = self?.isFetchingFirstPage.remove(key)
                    }
                }
            )
            .eraseToAnyPublisher()
    }

    /// Sonraki sayfayı getirir; mevcut cache ile birleştirir.
    func fetchStoreItemsNextPage(
        limit: Int = 10,
        key: QueryKey
    )
        -> AnyPublisher<(items: [StoreItem], nextCursor: String?), Error>
    {

        let cursor = queue.sync { itemsCache[key]?.nextCursor }
        guard let cursor, !cursor.isEmpty else {
            return Fail(error: RepoError.noMorePages).eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingNextPage.contains(key) }) {
            if let c = queue.sync(execute: { itemsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingNextPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getStoreItems(
                    limit: limit,
                    bearerToken: token,
                    cursor: cursor,
                    searchText: key.searchText,
                    sort: key.normalizedSortForService(),
                    gameId: key.gameId
                )
                .mapError { $0 as Error }
            }
            .map {
                [weak self] resp -> (items: [StoreItem], nextCursor: String?) in
                guard let self = self else {
                    return (resp.data ?? [], resp.cursor)
                }

                let merged: [StoreItem] = self.queue.sync {
                    let existing = self.itemsCache[key]?.value ?? []
                    let combined = existing + (resp.data ?? [])
                    let deduped = Self.dedup(combined, by: \.id)
                    self.itemsCache[key] = CachedPage(
                        value: deduped,
                        nextCursor: resp.cursor,
                        expiry: Date().addingTimeInterval(self.ttl)
                    )
                    return deduped
                }
                return (items: merged, nextCursor: resp.cursor)
            }
            .handleEvents(receiveCompletion: { [weak self] _ in
                self?.queue.async { _ = self?.isFetchingNextPage.remove(key) }
            })
            .eraseToAnyPublisher()
    }

    /// Parametreye göre sadece o sorgunun cache’ini temizler.
    func invalidateItems(for key: QueryKey) {
        queue.async { self.itemsCache.removeValue(forKey: key) }
    }

    /// Tüm StoreItems cache’ini temizler.
    func invalidateAllItems() {
        queue.async { self.itemsCache.removeAll() }
    }

    // MARK: - Mutations (invalidate / optimistic)

    /// Satın alma sonrası, ilgili item listelerini tazelemek istersen invalidation uygula.
    func didBuyStoreItem() {
        invalidateAllItems()
    }

    /// İlan silme sonrası invalidation
    func didDeleteStoreItem(id: String) {
        // Basit: hepsini invalidate et
        // (İstersen tüm cache’lerde id’yi lokalden de çıkarabilirsin)
        queue.async {
            for (k, page) in self.itemsCache {
                let filtered = page.value.filter { $0.id != id }
                self.itemsCache[k] = CachedPage(
                    value: filtered,
                    nextCursor: page.nextCursor,
                    expiry: page.expiry
                )
            }

            // Kullanıcı ilan listeleri (UserStoreItem.id aynı storeItem id’siyse)
            for (k, page) in self.userItemsCache {
                let filtered = page.value.filter { $0.id != id }
                self.userItemsCache[k] = CachedPage(
                    value: filtered,
                    nextCursor: page.nextCursor,
                    expiry: page.expiry
                )
            }
        }
    }

    /// İlan oluşturma sonrası invalidation (veya en güncel listelerin başına ekleme)
    func didCreateStoreItem(_ newItem: StoreItem) {
        // En basit: invalidateAllItems()
        // Burada küçük bir iyileştirme: paramsız (nil,nil) key’de en başa ekle
        queue.async {
            let defaultKey = QueryKey(searchText: nil, sort: nil, gameId: nil)
            if let page = self.itemsCache[defaultKey] {
                var list = page.value
                // mevcutsa çıkar, başa ekle
                list.removeAll { $0.id == newItem.id }
                list.insert(newItem, at: 0)
                self.itemsCache[defaultKey] = CachedPage(
                    value: list,
                    nextCursor: page.nextCursor,
                    expiry: Date().addingTimeInterval(self.ttl)
                )
            }
        }
    }

    // MARK: - Public API (User Bids)

    func fetchUserBidsFirstPage(
        userId: String,
        limit: Int = 20,
        forceRefresh: Bool = false
    )
        -> AnyPublisher<(items: [BidStoreItem], nextCursor: String?), Error>
    {

        let key = BidsKey(userId: userId)

        if !forceRefresh, let c = queue.sync(execute: { bidsCache[key] }),
            !c.isExpired
        {
            return Just((items: c.value, nextCursor: c.nextCursor))
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingBidsFirstPage.contains(key) }) {
            if let c = queue.sync(execute: { bidsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingBidsFirstPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getUserStoreBids(
                    limit: limit,
                    bearerToken: token,
                    userId: userId
                )
                .mapError { $0 as Error }
            }
            .map { resp -> (items: [BidStoreItem], nextCursor: String?) in
                (resp.data ?? [], resp.cursor)
            }
            .handleEvents(
                receiveOutput: { [weak self] output in
                    guard let self = self else { return }
                    self.queue.async {
                        self.bidsCache[key] = CachedPage(
                            value: output.items,
                            nextCursor: output.nextCursor,
                            expiry: Date().addingTimeInterval(self.ttl)
                        )
                    }
                },
                receiveCompletion: { [weak self] _ in
                    self?.queue.async {
                        _ = self?.isFetchingBidsFirstPage.remove(key)
                    }
                }
            )
            .eraseToAnyPublisher()
    }

    func fetchUserBidsNextPage(userId: String, limit: Int = 20)
        -> AnyPublisher<(items: [BidStoreItem], nextCursor: String?), Error>
    {

        let key = BidsKey(userId: userId)
        let cursor = queue.sync { bidsCache[key]?.nextCursor }
        guard let cursor, !cursor.isEmpty else {
            return Fail(error: RepoError.noMorePages).eraseToAnyPublisher()
        }

        if queue.sync(execute: { isFetchingBidsNextPage.contains(key) }) {
            if let c = queue.sync(execute: { bidsCache[key] }) {
                return Just((items: c.value, nextCursor: c.nextCursor))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        }

        queue.sync { _ = isFetchingBidsNextPage.insert(key) }

        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getUserStoreBids(
                    limit: limit,
                    bearerToken: token,
                    cursor: cursor,
                    userId: userId
                )
                .mapError { $0 as Error }
            }
            .map {
                [weak self] resp -> (items: [BidStoreItem], nextCursor: String?)
                in
                guard let self = self else {
                    return (resp.data ?? [], resp.cursor)
                }

                let merged: [BidStoreItem] = self.queue.sync {
                    let existing = self.bidsCache[key]?.value ?? []
                    let combined = existing + (resp.data ?? [])
                    let deduped = Self.dedup(combined, by: \.id)
                    self.bidsCache[key] = CachedPage(
                        value: deduped,
                        nextCursor: resp.cursor,
                        expiry: Date().addingTimeInterval(self.ttl)
                    )
                    return deduped
                }
                return (items: merged, nextCursor: resp.cursor)
            }
            .handleEvents(receiveCompletion: { [weak self] _ in
                self?.queue.async {
                    _ = self?.isFetchingBidsNextPage.remove(key)
                }
            })
            .eraseToAnyPublisher()
    }

    func invalidateBids(for userId: String) {
        queue.async {
            self.bidsCache.removeValue(forKey: BidsKey(userId: userId))
        }
    }

    func invalidateAllBids() {
        queue.async { self.bidsCache.removeAll() }
    }

    // Opsiyonel: başarılı bid sonrası lokal prepend
    func didPlaceBid(_ bid: BidStoreItem, for userId: String) {
        queue.async {
            let key = BidsKey(userId: userId)
            if let page = self.bidsCache[key] {
                var list = page.value
                list.removeAll { $0.id == bid.id }
                list.insert(bid, at: 0)
                self.bidsCache[key] = CachedPage(
                    value: list,
                    nextCursor: page.nextCursor,
                    expiry: Date().addingTimeInterval(self.ttl)
                )
            }
        }
    }

    // MARK: - Helpers

    enum RepoError: LocalizedError {
        case noMorePages
        var errorDescription: String? {
            switch self {
            case .noMorePages: return "No more pages."
            }
        }
    }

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
