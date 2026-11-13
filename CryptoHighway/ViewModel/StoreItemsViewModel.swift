//
//  StoreItemsViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 23.09.2025.
//  Revised to use StoreItemsRepository on 23.10.2025
//

import Foundation
import Combine

final class StoreItemsViewModel: ObservableObject {
    // MARK: - Lists
    @Published var items: [StoreItem] = []
    @Published var userBids: [BidStoreItem] = []

    // MARK: - Query (UI tarafından set edilebilir)
    @Published var searchText: String? = nil          // ör: "sword"
    @Published var sort: String? = nil                // "asc" | "desc" | nil
    @Published var gameId: String? = nil

    // MARK: - State (Store Items)
    @Published var isLoadingFirstPage: Bool = false
    @Published var isLoadingMore: Bool = false
    @Published var canLoadMore: Bool = true
    @Published var itemsError: String? = nil

    // MARK: - State (User Bids)
    @Published var isLoadingBidsFirstPage: Bool = false
    @Published var isLoadingBidsMore: Bool = false
    @Published var canLoadMoreBids: Bool = true
    @Published var bidsError: String? = nil

    // MARK: - Mutations error states
    @Published var buyStoreError: String? = nil
    @Published var bidStoreError: String? = nil
    @Published var marketBuyError: String? = nil
    @Published var lastMarketBuyResult: MarketBuyResult? = nil
    @Published var createStoreItemError: String? = nil
    @Published var deleteStoreItemError: String? = nil
    
    // MARK: - User Store Items
    @Published var userStoreItems: [UserStoreItem] = []

    @Published var isLoadingUserItemsFirstPage: Bool = false
    @Published var isLoadingUserItemsMore: Bool = false
    @Published var canLoadMoreUserItems: Bool = true
    @Published var userItemsError: String? = nil
    
    // MARK: - User Store Items Bids (ilanlarıma gelen teklifler)
    @Published var userStoreItemsBids: [BidStoreItem] = []
    @Published var isLoadingUserItemsBidsFirstPage: Bool = false
    @Published var isLoadingUserItemsBidsMore: Bool = false
    @Published var canLoadMoreUserItemsBids: Bool = true
    @Published var userItemsBidsError: String? = nil
    
    // MARK: - User Store Bids (/users/{id}/store/bids)
    @Published var userStoreBids: [UserStoreBids] = []
    @Published var isLoadingUserStoreBidsFirstPage: Bool = false
    @Published var isLoadingUserStoreBidsMore: Bool = false
    @Published var canLoadMoreUserStoreBids: Bool = true
    @Published var userStoreBidsError: String? = nil


    //MARK: Accept Bid States
    @Published var isAcceptingBid: Bool = false
    @Published var acceptBidError: String? = nil
    
    //MARK: Reject Bid States
    @Published var isRejectingBid: Bool = false
    @Published var rejectBidError: String? = nil
    @Published var isCancellingBid: Bool = false
    @Published var cancelBidError: String? = nil

    private var cancellables = Set<AnyCancellable>()
    /// X162: her liste ailesinde yalnız EN SON çıkan ilk sayfa isteği yazar; uçuş
    /// sürerken gelen `forceRefresh` (filtre değişimi · alım/teklif sonrası tazeleme)
    /// atılmaz. Önceden atılıyordu: ESKİ filtrenin uçuştaki sonucu son hâl oluyordu.
    /// Devam sayfası yalnız arada yeni ilk sayfa çıkmadıysa eklenir.
    private var sira = SKYanitSirasi()

    // MARK: - Helpers
    private func currentKey() -> StoreItemsRepository.QueryKey {
        StoreItemsRepository.QueryKey(searchText: searchText, sort: sort, gameId: gameId)
    }
    
    // MARK: - User Store Bids: First Page
    func loadUserStoreBidsFirstPage(
        forceRefresh: Bool = false,
        limit: Int = 20
    ) {
        guard !isLoadingUserStoreBidsFirstPage || forceRefresh else { return }
        let n = sira.basla("storeBids")
        userStoreBidsError = nil
        isLoadingUserStoreBidsFirstPage = true

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.userStoreBidsError = "User not logged in"
            self.isLoadingUserStoreBidsFirstPage = false
            return
        }

        StoreItemsRepository.shared
            .fetchUserStoreBidsFirstPage(
                userId: userId,
                limit: limit,
                forceRefresh: forceRefresh
            )
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self, self.sira.yazar("storeBids", n) else { return }
                self.isLoadingUserStoreBidsFirstPage = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.userStoreBidsError = appError.localizedMessage
                }
            } receiveValue: { [weak self] output in
                guard let self, self.sira.yazar("storeBids", n) else { return }
                self.userStoreBids = output.items
                self.canLoadMoreUserStoreBids = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - User Store Bids: Load More
    func loadMoreUserStoreBids(limit: Int = 20) {
        guard canLoadMoreUserStoreBids, !isLoadingUserStoreBidsMore else { return }
        // X162: bu sayfa hangi ilk sayfanın devamı — arada yeni ilk sayfa çıkarsa yanıt eklenmez.
        let nesil = sira.sonNo("storeBids")
        userStoreBidsError = nil
        isLoadingUserStoreBidsMore = true

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.userStoreBidsError = "User not logged in"
            self.isLoadingUserStoreBidsMore = false
            return
        }

        StoreItemsRepository.shared
            .fetchUserStoreBidsNextPage(userId: userId, limit: limit)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingUserStoreBidsMore = false
                guard self.sira.yazar("storeBids", nesil) else { return }
                if case .failure(let err) = completion {
                    self.canLoadMoreUserStoreBids = false
                    let appError = ErrorMapper.toAppError(err)
                    self.userStoreBidsError = appError.localizedMessage
                }
            } receiveValue: { [weak self] output in
                guard let self, self.sira.yazar("storeBids", nesil) else { return }
                self.userStoreBids = Self.dedup(self.userStoreBids + output.items, by: \.id)
                self.canLoadMoreUserStoreBids = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }
    
    
    func refreshUserStoreBids(limit: Int = 20) {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        StoreItemsRepository.shared.invalidateUserStoreBids(for: userId)
        loadUserStoreBidsFirstPage(forceRefresh: true, limit: limit)
    }

    
    // MARK: - User Store Items Bids: First Page
    func loadUserStoreItemsBidsFirstPage(
        forceRefresh: Bool = false,
        limit: Int = 20
    ) {
        guard !isLoadingUserItemsBidsFirstPage || forceRefresh else { return }
        let n = sira.basla("itemsBids")
        userItemsBidsError = nil
        isLoadingUserItemsBidsFirstPage = true

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.userItemsBidsError = "User not logged in"
            self.isLoadingUserItemsBidsFirstPage = false
            return
        }

        StoreItemsRepository.shared
            .fetchUserStoreItemsBidsFirstPage(
                userId: userId,
                limit: limit,
                forceRefresh: forceRefresh
            )
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self, self.sira.yazar("itemsBids", n) else { return }
                self.isLoadingUserItemsBidsFirstPage = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.userItemsBidsError = appError.localizedMessage
                }
            } receiveValue: { [weak self] output in
                guard let self, self.sira.yazar("itemsBids", n) else { return }
                self.userStoreItemsBids = output.items
                self.canLoadMoreUserItemsBids = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }

    // MARK: - User Store Items Bids: Load More
    func loadMoreUserStoreItemsBids(limit: Int = 20) {
        guard canLoadMoreUserItemsBids, !isLoadingUserItemsBidsMore else { return }
        // X162: bu sayfa hangi ilk sayfanın devamı — arada yeni ilk sayfa çıkarsa yanıt eklenmez.
        let nesil = sira.sonNo("itemsBids")
        userItemsBidsError = nil
        isLoadingUserItemsBidsMore = true

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.userItemsBidsError = "User not logged in"
            self.isLoadingUserItemsBidsMore = false
            return
        }

        StoreItemsRepository.shared
            .fetchUserStoreItemsBidsNextPage(userId: userId, limit: limit)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingUserItemsBidsMore = false
                guard self.sira.yazar("itemsBids", nesil) else { return }
                if case .failure(let err) = completion {
                    self.canLoadMoreUserItemsBids = false
                    let appError = ErrorMapper.toAppError(err)
                    self.userItemsBidsError = appError.localizedMessage
                }
            } receiveValue: { [weak self] output in
                guard let self, self.sira.yazar("itemsBids", nesil) else { return }
                self.userStoreItemsBids = Self.dedup(self.userStoreItemsBids + output.items, by: \.id)
                self.canLoadMoreUserItemsBids = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }

    func refreshUserStoreItemsBids(limit: Int = 20) {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        StoreItemsRepository.shared.invalidateUserItemsBids(for: userId)
        loadUserStoreItemsBidsFirstPage(forceRefresh: true, limit: limit)
    }

    
    
    // MARK: - User Store Items: First Page
    func loadUserStoreItemsFirstPage(
        forceRefresh: Bool = false,
        limit: Int = 20
    ) {
        guard !isLoadingUserItemsFirstPage || forceRefresh else { return }
        let n = sira.basla("userItems")
        userItemsError = nil
        isLoadingUserItemsFirstPage = true

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.userItemsError = "User not logged in"
            self.isLoadingUserItemsFirstPage = false
            return
        }

        StoreItemsRepository.shared
            .fetchUserStoreItemsFirstPage(
                userId: userId,
                limit: limit,
                forceRefresh: forceRefresh
            )
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self, self.sira.yazar("userItems", n) else { return }
                self.isLoadingUserItemsFirstPage = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.userItemsError = appError.localizedMessage
                }
            } receiveValue: { [weak self] output in
                guard let self, self.sira.yazar("userItems", n) else { return }
                self.userStoreItems = output.items
                self.canLoadMoreUserItems = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - User Store Items: Load More
    func loadMoreUserStoreItems(limit: Int = 20) {
        guard canLoadMoreUserItems, !isLoadingUserItemsMore else { return }
        // X162: bu sayfa hangi ilk sayfanın devamı — arada yeni ilk sayfa çıkarsa yanıt eklenmez.
        let nesil = sira.sonNo("userItems")
        userItemsError = nil
        isLoadingUserItemsMore = true

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.userItemsError = "User not logged in"
            self.isLoadingUserItemsMore = false
            return
        }

        StoreItemsRepository.shared
            .fetchUserStoreItemsNextPage(userId: userId, limit: limit)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingUserItemsMore = false
                guard self.sira.yazar("userItems", nesil) else { return }
                if case .failure(let err) = completion {
                    self.canLoadMoreUserItems = false
                    let appError = ErrorMapper.toAppError(err)
                    self.userItemsError = appError.localizedMessage
                }
            } receiveValue: { [weak self] output in
                guard let self, self.sira.yazar("userItems", nesil) else { return }
                self.userStoreItems = Self.dedup(self.userStoreItems + output.items, by: \.id)
                self.canLoadMoreUserItems = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }

    func refreshUserStoreItems(limit: Int = 20) {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        StoreItemsRepository.shared.invalidateUserItems(for: userId)
        loadUserStoreItemsFirstPage(forceRefresh: true, limit: limit)
    }


    

    // MARK: - Store Items: First Page
    func loadFirstPage(forceRefresh: Bool = false, limit: Int = 10) {
        guard !isLoadingFirstPage || forceRefresh else { return }
        let n = sira.basla("items")
        itemsError = nil
        isLoadingFirstPage = true

        let key = currentKey()
        StoreItemsRepository.shared
            .fetchStoreItemsFirstPage(limit: limit, key: key, forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self, self.sira.yazar("items", n) else { return }
                self.isLoadingFirstPage = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.itemsError = appError.localizedMessage
                }
            } receiveValue: { [weak self] output in
                guard let self, self.sira.yazar("items", n) else { return }
                self.items = output.items
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }

    // MARK: - Store Items: Load More
    func loadMore(limit: Int = 10) {
        guard canLoadMore, !isLoadingMore else { return }
        // X162: bu sayfa hangi ilk sayfanın devamı — arada yeni ilk sayfa çıkarsa yanıt eklenmez.
        let nesil = sira.sonNo("items")
        itemsError = nil
        isLoadingMore = true

        let key = currentKey()
        StoreItemsRepository.shared
            .fetchStoreItemsNextPage(limit: limit, key: key)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingMore = false
                guard self.sira.yazar("items", nesil) else { return }
                if case .failure(let err) = completion {
                    // noMorePages dahil
                    self.canLoadMore = false
                    let appError = ErrorMapper.toAppError(err)
                    self.itemsError = appError.localizedMessage
                }
            } receiveValue: { [weak self] output in
                guard let self, self.sira.yazar("items", nesil) else { return }
                // Repo zaten merge + dedup yaptı; yine de güvenli kalalım:
                self.items = Self.dedup(self.items + output.items, by: \.id)
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }

    // MARK: - Store Items: Refresh (pull-to-refresh)
    func refresh() {
        let key = currentKey()
        StoreItemsRepository.shared.invalidateItems(for: key)
        loadFirstPage(forceRefresh: true)
    }

    // MARK: - User Bids: First Page
    func loadUserBidsFirstPage(forceRefresh: Bool = false, limit: Int = 20) {
        guard !isLoadingBidsFirstPage || forceRefresh else { return }
        let n = sira.basla("bids")
        bidsError = nil
        isLoadingBidsFirstPage = true

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.bidsError = "User not logged in"
            self.isLoadingBidsFirstPage = false
            return
        }

        StoreItemsRepository.shared
            .fetchUserBidsFirstPage(userId: userId, limit: limit, forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self, self.sira.yazar("bids", n) else { return }
                self.isLoadingBidsFirstPage = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.bidsError = appError.localizedMessage
                }
            } receiveValue: { [weak self] output in
                guard let self, self.sira.yazar("bids", n) else { return }
                self.userBids = output.items
                self.canLoadMoreBids = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }

    // MARK: - User Bids: Load More
    func loadMoreUserBids(limit: Int = 20) {
        guard canLoadMoreBids, !isLoadingBidsMore else { return }
        // X162: bu sayfa hangi ilk sayfanın devamı — arada yeni ilk sayfa çıkarsa yanıt eklenmez.
        let nesil = sira.sonNo("bids")
        bidsError = nil
        isLoadingBidsMore = true

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.bidsError = "User not logged in"
            self.isLoadingBidsMore = false
            return
        }

        StoreItemsRepository.shared
            .fetchUserBidsNextPage(userId: userId, limit: limit)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingBidsMore = false
                guard self.sira.yazar("bids", nesil) else { return }
                if case .failure(let err) = completion {
                    self.canLoadMoreBids = false
                    let appError = ErrorMapper.toAppError(err)
                    self.bidsError = appError.localizedMessage
                }
            } receiveValue: { [weak self] output in
                guard let self, self.sira.yazar("bids", nesil) else { return }
                self.userBids = Self.dedup(self.userBids + output.items, by: \.id)
                self.canLoadMoreBids = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }

    func refreshUserBids() {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        StoreItemsRepository.shared.invalidateBids(for: userId)
        loadUserBidsFirstPage(forceRefresh: true)
    }

    // MARK: - Mutations

    /// BUY
    func buyStoreItem(id: String, onSuccess: (() -> Void)? = nil) {
        buyStoreError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.buyStoreItem(id: id, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                switch completion {
                case .finished:
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    // Store item buy success — soft chime + light haptic.
                    SFXManager.shared.play(.success, haptic: .medium)
                    // Cache invalidate + local optimizasyon
                    StoreItemsRepository.shared.didBuyStoreItem()
                    self.items.removeAll { $0.id == id }
                    onSuccess?()
                case .failure(let err):
                    let appError = ErrorMapper.toAppError(err)
                    self.buyStoreError = appError.localizedMessage
                    SFXManager.shared.play(.error, haptic: .warning)
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }

    /// MARKET BUY — cascading fill (en ucuz active order'lardan başlar).
    /// İki giriş yolu: itemCode+level direkt veya referenceStoreItemId (per-order tap UX).
    /// Backend MarketBuyResult döner (filledQuantity, totalGoldSpent, orderCount, avgPrice, partial).
    func marketBuy(
        itemCode: String? = nil,
        level: Int? = nil,
        referenceStoreItemId: String? = nil,
        quantity: Int,
        onSuccess: ((MarketBuyResult) -> Void)? = nil
    ) {
        marketBuyError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.marketBuyStoreItem(
                    itemCode: itemCode,
                    level: level,
                    referenceStoreItemId: referenceStoreItemId,
                    quantity: quantity,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                switch completion {
                case .finished:
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    StoreItemsRepository.shared.didBuyStoreItem()
                case .failure(let err):
                    let appError = ErrorMapper.toAppError(err)
                    self.marketBuyError = appError.localizedMessage
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.lastMarketBuyResult = response.data
                onSuccess?(response.data)
                // Listede SOLD olan order'ları temizle (backend cascading fill etti)
                self.refresh()
            }
            .store(in: &cancellables)
    }

    /// BID
    func bidStoreItem(id: String, bid: String, onSuccess: (() -> Void)? = nil) {
        bidStoreError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.bidStoreItem(id: id, bid: bid, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                switch completion {
                case .finished:
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    onSuccess?()
                case .failure(let err):
                    let appError = ErrorMapper.toAppError(err)
                    self.bidStoreError = appError.localizedMessage
//                    print(self.bidStoreError)
                }
            } receiveValue: { [weak self] resp in
                guard self != nil else { return }
                if let userId = FirebaseAuthService.shared.currentUser?.uid,
                   let placedBid = resp.data {
                    StoreItemsRepository.shared.didPlaceBid(placedBid, for: userId)
                }
            }
            .store(in: &cancellables)
    }

    /// DELETE
    func deleteStoreItem(id: String, onSuccess: (() -> Void)? = nil) {
        deleteStoreItemError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.deleteStoreItem(id: id, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                switch completion {
                case .finished:
                    // Delist — 'raftan alma' fermuarı (feeling).
                    SFXManager.shared.playEnhanced(.unequip, haptic: .light)
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    StoreItemsRepository.shared.didDeleteStoreItem(id: id)
                    self.items.removeAll { $0.id == id }
                    self.userStoreItems.removeAll { $0.id == id }
                    onSuccess?()
                case .failure(let err):
                    let appError = ErrorMapper.toAppError(err)
                    self.deleteStoreItemError = appError.localizedMessage
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }

    /// CREATE
    func createStoreItem(userItemId: String,
                         price: String,
                         quantity: Int?,
                         note: String?,
                         onSuccess: (() -> Void)? = nil,
                         onFailure: ((String) -> Void)? = nil) {
        createStoreItemError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.createStoreItem(
                    bearerToken: token,
                    userItemId: userItemId,
                    price: price,
                    quantity: quantity,
                    note: note
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                switch completion {
                case .finished:
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    onSuccess?()
                case .failure(let err):
                    let appError = ErrorMapper.toAppError(err)
                    self.createStoreItemError = appError.localizedMessage
                    // Cover/sheet altında toast görünmeyen yüzeyler için doğrudan kanal.
                    onFailure?(appError.localizedMessage)
//                    print(createStoreItemError)
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                if let newItem = resp.data {
                    // Repo’ya haber ver
                    StoreItemsRepository.shared.didCreateStoreItem(newItem)
                    // UI’da da anında göstermek istersen:
                    self.items.removeAll { $0.id == newItem.id }
                    self.items.insert(newItem, at: 0)
                    
                    StoreItemsRepository.shared.invalidateAllUserItems()
                } else {
                    // garanti olsun: tüm cache’i tazele
                    StoreItemsRepository.shared.invalidateAllItems()
                    StoreItemsRepository.shared.invalidateAllUserItems()
                }
            }
            .store(in: &cancellables)
    }
    
    //MARK: Accept Bid
    func acceptBid(id: String, onSuccess: (()->Void)? = nil, onFailure: ((String)->Void)? = nil){
        // Çift-ateş kilidi — rejectBid ikizi (akış avı: aynı tuzak).
        guard !isAcceptingBid else { return }
        isAcceptingBid = true
        acceptBidError = nil
        
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.isAcceptingBid = false
            self.acceptBidError = "User Not Logged In"
            onFailure?("User Not Logged In")
            return
        }
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.acceptBid(id: id, userId: userId, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else {return}
                self.isAcceptingBid = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.acceptBidError = appError.localizedMessage
                    onFailure?(appError.localizedMessage)
                } else {
                    // SATTIN — alıcı teklifini kabul ettin, gold geldi.
                    // En saf seller-side 'money in / winner' anı: coin yağmuru.
                    SFXManager.shared.playEnhanced(.win, haptic: .successPop)
                    onSuccess?()
                }
            } receiveValue: { [weak self] resp in
                guard let self else {return}
                self.userStoreItemsBids.removeAll { $0.id == resp.data.id }
            }
            .store(in: &cancellables)
    }
    
    //MARK: Reject Bid
    func rejectBid(id: String, onSuccess: (()->Void)? = nil, onFailure: ((String)->Void)? = nil){
        // Çift-ateş kilidi — istek uçuştayken ikinci tap no-op.
        guard !isRejectingBid else { return }
        isRejectingBid = true
        rejectBidError = nil

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.isRejectingBid = false
            self.rejectBidError = "User Not Logged In"
            onFailure?("User Not Logged In")
            return
        }
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.rejectBid(id: id, userId: userId, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else {return}
                self.isRejectingBid = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.rejectBidError = appError.localizedMessage
                    // Sessiz asılma yasak — başarısızlık çağırana da söylenir.
                    onFailure?(appError.localizedMessage)
                } else {
                    // Teklif reddi — nötr soft-pop (negatif ton değil).
                    SFXManager.shared.playEnhanced(.dismiss, haptic: .light)
                    onSuccess?()
                }
            } receiveValue: { [weak self] resp in
                guard let self else {return}
                self.userStoreItemsBids.removeAll { $0.id == resp.data.id }
            }
            .store(in: &cancellables)
    }

    /// GİDEN teklifi geri çeker — rezerve edilen P1X serbest kalır.
    ///
    /// 🔴 Zincirin son halkası (2026-08-17). Teklif verilirken P1X REZERVE
    /// ediliyor; sunucudaki iptal ucu ölü bir tabloyu yazdığı için her zaman
    /// 409 dönüyordu ve emirde `expiresAt` yoktu → para süresiz kilitliydi.
    /// Sunucu onarıldı, ama istemcide bu çağrı HİÇ YOKTU.
    ///
    /// `rejectBid`in birebir emsali; TEK farkı hangi listeden düştüğü:
    /// reject GELEN tekliftir (`userStoreItemsBids`), bu GİDEN (`userStoreBids`).
    func cancelBid(id: String, onSuccess: (()->Void)? = nil, onFailure: ((String)->Void)? = nil){
        // Çift-ateş kilidi — istek uçuştayken ikinci tap no-op.
        guard !isCancellingBid else { return }
        isCancellingBid = true
        cancelBidError = nil

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.isCancellingBid = false
            self.cancelBidError = "User Not Logged In"
            onFailure?("User Not Logged In")
            return
        }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.cancelBid(id: id, userId: userId, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else {return}
                self.isCancellingBid = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.cancelBidError = appError.localizedMessage
                    // Sessiz asılma yasak — başarısızlık çağırana da söylenir.
                    onFailure?(appError.localizedMessage)
                } else {
                    // Geri çekme nötr bir eylem: soft-pop, kutlama değil.
                    SFXManager.shared.playEnhanced(.dismiss, haptic: .light)
                    onSuccess?()
                }
            } receiveValue: { [weak self] resp in
                guard let self else {return}
                self.userStoreBids.removeAll { $0.id == resp.data.id }
            }
            .store(in: &cancellables)
    }

    // MARK: - Utilities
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
