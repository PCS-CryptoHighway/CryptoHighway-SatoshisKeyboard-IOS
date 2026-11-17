//
//  OrderViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 28.10.2025.
//

import Combine
import Foundation

@MainActor
final class OrderViewModel: ObservableObject {

    // MARK: - Dependencies
    private let repository = OrdersRepository.shared

    // MARK: - State
    @Published var orders: [Order] = []
    @Published var createError: AppError?
    @Published var isLoadingCreate = false

    @Published var getOrderError: String?
    @Published var isRefreshing = false
    @Published var isLoadingMore = false
    @Published var canLoadMore = true

    //MARK: Cancel Order
    @Published var cancelOrderError: String?
    @Published var isCancellingOrder: Bool = false

    //MARK: Edit Order
    @Published var editOrderError: String?
    @Published var isEditingOrder: Bool = false

    // Sayfalama kontrolü
    @Published private(set) var nextCursor: String? = nil
    var pageSize: Int = 6

    // Duplicate koruması
    private var seenIds = Set<String>()

    private var cancellables = Set<AnyCancellable>()
    /// X162: emir listesinde yalnız EN SON çıkan tazeleme yazar. Uçuş sürerken
    /// gelen `forceRefresh` (emir · TP/SL · hepsini kapat sonrası) ya da başka
    /// sekmenin (`targetStatus`/`mode`) isteği atılıyordu → POST'tan önceki ya da
    /// başka sekmenin listesi son hâl oluyordu. Devam sayfası nesil kapısından geçer.
    private var sira = SKYanitSirasi()
    private var ucustakiSorgu: String?
    /// X162: yerelde iptal edilen emir → iptal anındaki son istek numarası. O ve
    /// önceki isteklerin yanıtı iptal edilen emri listeye geri getirmez.
    private var iptalDamgasi: [String: Int] = [:]

    // MARK: - Create Order
    func createOrder(
        symbol: String,
        side: String,
        type: String,
        mode: String,
        marginUsd: String,
        price: String? = nil,
        onSuccess: (() -> Void)? = nil
    ) {
        createError = nil
        isLoadingCreate = true

        #if DEBUG
        print("🟡 getTokenAsync starting...")
        #endif
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                #if DEBUG
                print("🟢 Token received, calling OrderService.createOrder...")
                #endif
                return OrderService.shared.createOrder(
                    symbol: symbol,
                    side: side,
                    type: type,
                    mode: mode,
                    baseEnergy: marginUsd,
                    price: price,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingCreate = false
                if case .failure(let apiErr) = completion {
                    #if DEBUG
                    print("🔴 createOrder FAILED: \(apiErr)")
                    #endif
                    let appError = ErrorMapper.toAppError(apiErr)
                    self.createError = appError
                } else {
                    #if DEBUG
                    print("🟢 createOrder SUCCESS")
                    #endif
                    self.repository.invalidateOnMutation()
                    onSuccess?()
                }
            } receiveValue: { _ in
                #if DEBUG
                print("🟢 createOrder response received")
                #endif
            }
            .store(in: &cancellables)
    }

    // MARK: - First Load / Refresh (with cache)
    func refreshOrders(
        targetStatus: String? = "PENDING",
        mode: String? = "MARKET",
        forceRefresh: Bool = false,
        onSuccess: (() -> Void)? = nil
    ) {

        let sorgu = "\(targetStatus ?? "-")|\(mode ?? "-")"
        guard !isRefreshing || forceRefresh || sorgu != ucustakiSorgu else {
            return
        }
        ucustakiSorgu = sorgu
        let n = sira.basla("orders")

        getOrderError = nil
        isRefreshing = true
        nextCursor = nil
        canLoadMore = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [repository, pageSize] token in
                repository.fetchOrders(
                    bearerToken: token,
                    status: targetStatus,
                    mode: mode,
                    limit: pageSize,
                    cursor: nil,
                    forceRefresh: forceRefresh
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self, self.sira.yazar("orders", n) else { return }
                self.isRefreshing = false
                self.ucustakiSorgu = nil
                if case .failure(let apiErr) = completion {
                    let appError = ErrorMapper.toAppError(apiErr)
                    self.getOrderError = appError.localizedMessage
                } else {
                    onSuccess?()
                }
            } receiveValue: { [weak self] result in
                guard let self, self.sira.yazar("orders", n) else { return }

                var uniqueOrders: [Order] = []
                var tempSeenIds = Set<String>()
                for order in result.orders {
                    // X162: istek çıktıktan SONRA yerelde iptal edilen emir geri gelmez.
                    if SKYanitSirasi.canliKalir(canliDamga: self.iptalDamgasi[order.id], yanitNo: n) { continue }
                    if !tempSeenIds.contains(order.id) {
                        tempSeenIds.insert(order.id)
                        uniqueOrders.append(order)
                    }
                }

                self.seenIds = tempSeenIds
                self.orders = uniqueOrders

                self.nextCursor = result.cursor
                // X365 · denetim tur 19 § 5: sunucu son sayfada da imleç döndürür — sayfa dolmadıysa devamı yok.
                self.canLoadMore = result.cursor != nil && result.orders.count >= self.pageSize   // `PositionsViewModel.sonrakiSayfaVar` kuralı (x162 dosyayı tek derler)
            }
            .store(in: &cancellables)
    }

    // MARK: - Pagination
    func loadMoreOrders(
        targetStatus: String? = "PENDING",
        mode: String? = "MARKET",
        onSuccess: (() -> Void)? = nil
    ) {
        if isRefreshing { return }
        guard canLoadMore, !isLoadingMore else { return }
        // X162: bu sayfa hangi tazelemenin devamı — arada yeni tazeleme çıkarsa yanıt eklenmez.
        let nesil = sira.sonNo("orders")
        getOrderError = nil
        isLoadingMore = true

        let cursor = nextCursor

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [repository, pageSize] token in
                repository.fetchOrders(
                    bearerToken: token,
                    status: targetStatus,
                    mode: mode,
                    limit: pageSize,
                    cursor: cursor,
                    forceRefresh: false
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingMore = false
                guard self.sira.yazar("orders", nesil) else { return }
                if case .failure(let apiErr) = completion {
                    let appError = ErrorMapper.toAppError(apiErr)
                    self.getOrderError = appError.localizedMessage
                } else {
                    onSuccess?()
                }
            } receiveValue: { [weak self] result in
                guard let self, self.sira.yazar("orders", nesil) else { return }

                var uniqueNewOrders: [Order] = []

                for order in result.orders {
                    if SKYanitSirasi.canliKalir(canliDamga: self.iptalDamgasi[order.id], yanitNo: nesil) { continue }
                    if !self.seenIds.contains(order.id) {
                        self.seenIds.insert(order.id)
                        uniqueNewOrders.append(order)
                    }
                }

                self.orders.append(contentsOf: uniqueNewOrders)
                self.nextCursor = result.cursor
                // X365 · denetim tur 19 § 5: sunucu son sayfada da imleç döndürür — sayfa dolmadıysa devamı yok.
                self.canLoadMore = result.cursor != nil && result.orders.count >= self.pageSize   // `PositionsViewModel.sonrakiSayfaVar` kuralı (x162 dosyayı tek derler)
            }
            .store(in: &cancellables)
    }

    //MARK: Cancel Orders
    func cancelOrder(id: String, onSuccess: (() -> Void)? = nil) {
        guard let index = orders.firstIndex(where: { $0.id == id }) else {
            return
        }
        let removedOrder = orders[index]

        orders.remove(at: index)
        iptalDamgasi[id] = sira.sonNo("orders")

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                OrderService.shared.cancelOrders(id: id, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isCancellingOrder = false
                switch completion {
                case .finished:
                    self.repository.invalidateOnMutation()
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    onSuccess?()
                case .failure(let error):
                    self.iptalDamgasi[id] = nil
                    self.orders.insert(removedOrder, at: min(index, self.orders.count))
                    let appError = ErrorMapper.toAppError(error)
                    self.cancelOrderError = appError.localizedMessage
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)
    }

    //MARK: Edit Order
    func editOrder(
        id: String,
        takeProfitPrice: String?,
        stopLossPrice: String?,
        onSuccess: (() -> Void)? = nil
    ) {
        editOrderError = nil
        isEditingOrder = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                OrderService.shared.editOrder(
                    id: id,
                    takeProfitPrice: takeProfitPrice,
                    stopLossPrice: stopLossPrice,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isEditingOrder = false
                switch completion {
                case .finished:
                    self.repository.invalidateOnMutation()
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.editOrderError = appError.localizedMessage
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)

    }

    nonisolated func cancelAllRequests() {
        // cancellables'a doğrudan erişemeyiz, Task kullanmalıyız
        Task { @MainActor [weak self] in
            self?.cancellables.forEach { $0.cancel() }
            self?.cancellables.removeAll()
        }
    }

    // deinit'te artık güvenle çağırabilirsiniz
    deinit {
        cancelAllRequests()
    }
}
