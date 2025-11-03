import Combine
import Foundation

@MainActor
final class OrderViewModel: ObservableObject {
    // MARK: - State
    @Published var orders: [Order] = []
    @Published var createError: String?
    @Published var isLoadingCreate = false

    @Published var getOrderError: String?
    @Published var isRefreshing = false  // ilk yükleme / pull-to-refresh
    @Published var isLoadingMore = false  // sayfalama yüklemesi
    @Published var canLoadMore = true  // nextCursor geldikçe true

    //MARK: Cancel Order
    @Published var cancelOrderError: String?
    @Published var isCancellingOrder: Bool = false

    //MARK: Edit Order
    @Published var editOrderError: String?
    @Published var isEditingOrder: Bool = false

    // Sayfalama kontrolü
    private(set) var nextCursor: String? = nil
    var pageSize: Int = 6

    // Duplicate koruması
    private var seenIds = Set<String>()

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Create Order
    func createOrder(
        symbol: String,
        side: String,
        type: String,
        mode: String,
        marginUsd: String,
        price: String? = nil,
        leverage: Int,
        onSuccess: (() -> Void)? = nil
    ) {
        createError = nil
        isLoadingCreate = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                OrderService.shared.createOrder(
                    symbol: symbol,
                    side: side,
                    type: type,
                    mode: mode,
                    marginUsd: marginUsd,
                    price: price,
                    leverage: leverage,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingCreate = false
                if case .failure(let apiErr) = completion {
                    self.createError = apiErr.localizedDescription
                } else {
                    onSuccess?()
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)
    }

    // MARK: - First Load / Refresh
    /// Listeyi baştan çeker ve sayfalama durumunu sıfırlar.
    func refreshOrders(
        targetStatus: String? = "PENDING",
        onSuccess: (() -> Void)? = nil
    ) {
        getOrderError = nil
        isRefreshing = true
        nextCursor = nil
        canLoadMore = true
        seenIds.removeAll()

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                OrderService.shared.getOrders(
                    bearerToken: token,
                    limit: self.pageSize,
                    cursor: nil,
                    status: targetStatus
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isRefreshing = false
                if case .failure(let apiErr) = completion {
                    self.getOrderError = apiErr.localizedDescription
                } else {
                    onSuccess?()
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                // duplicate korumalı set
                self.orders = resp.data.filter { order in
                    if self.seenIds.contains(order.id) { return false }
                    self.seenIds.insert(order.id)
                    return true
                }
                self.nextCursor = resp.cursor
                self.canLoadMore = (resp.cursor != nil)
            }
            .store(in: &cancellables)
    }

    // MARK: - Pagination
    /// Mevcut `nextCursor` ile devamını çeker.
    func loadMoreOrders(
        targetStatus: String? = "PENDING",
        onSuccess: (() -> Void)? = nil
    ) {
        guard canLoadMore, !isLoadingMore else { return }
        getOrderError = nil
        isLoadingMore = true

        let cursor = nextCursor

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                OrderService.shared.getOrders(
                    bearerToken: token,
                    limit: self.pageSize,
                    cursor: cursor,
                    status: targetStatus
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingMore = false
                if case .failure(let apiErr) = completion {
                    self.getOrderError = apiErr.localizedDescription
                } else {
                    onSuccess?()
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                let newOnes = resp.data.filter { order in
                    if self.seenIds.contains(order.id) { return false }
                    self.seenIds.insert(order.id)
                    return true
                }
                self.orders.append(contentsOf: newOnes)
                self.nextCursor = resp.cursor
                self.canLoadMore = (resp.cursor != nil)
            }
            .store(in: &cancellables)
    }

    //MARK: Cancel Orders
    func cancelOrder(id: String, onSuccess: (() -> Void)? = nil) {
        cancelOrderError = nil
        isCancellingOrder = true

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
                    onSuccess?()
                case .failure(let error):
                    self.cancelOrderError = error.localizedDescription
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
                    onSuccess?()
                case .failure(let error):
                    self.editOrderError = error.localizedDescription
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
