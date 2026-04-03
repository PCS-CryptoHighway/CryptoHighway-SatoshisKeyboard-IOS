import Foundation
import Combine

@MainActor
final class AdminCaravanViewModel: ObservableObject {
    // MARK: - Store Products
    @Published var storeProducts: [AdminStoreProduct] = []
    @Published var isStoreProductsLoading = false

    // MARK: - Top-Ups
    @Published var topUps: [AdminTopUp] = []
    @Published var isTopUpsLoading = false
    @Published var topUpsCursor: String?

    // MARK: - Caravan Items
    @Published var caravanItems: [AdminCaravanItem] = []
    @Published var isCaravanItemsLoading = false
    @Published var caravanItemsCursor: String?

    // MARK: - Shared
    @Published var isSaving = false
    @Published var errorMessage: String?
    @Published var showDeleteConfirm = false
    @Published var deleteTarget: (type: String, id: String)?

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Store Products
    func loadStoreProducts() {
        isStoreProductsLoading = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminCaravanService.shared.getStoreProducts(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isStoreProductsLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] response in
                self?.storeProducts = response.data
            }
            .store(in: &cancellables)
    }

    func createStoreProduct(_ body: CreateStoreProductRequest, onSuccess: @escaping () -> Void) {
        isSaving = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminCaravanService.shared.createStoreProduct(body: body, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func updateStoreProduct(id: String, _ body: UpdateStoreProductRequest, onSuccess: @escaping () -> Void) {
        isSaving = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminCaravanService.shared.updateStoreProduct(id: id, body: body, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func deleteStoreProduct(id: String, onSuccess: @escaping () -> Void) {
        isSaving = true
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminCaravanService.shared.deleteStoreProduct(id: id, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    // MARK: - Top-Ups
    func loadTopUps(refresh: Bool = false) {
        if refresh { topUpsCursor = nil }
        isTopUpsLoading = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminCaravanService.shared.getTopUps(cursor: self.topUpsCursor, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isTopUpsLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] response in
                if refresh { self?.topUps = response.data }
                else { self?.topUps.append(contentsOf: response.data) }
                self?.topUpsCursor = response.cursor
            }
            .store(in: &cancellables)
    }

    func createTopUp(_ body: CreateTopUpRequest, onSuccess: @escaping () -> Void) {
        isSaving = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminCaravanService.shared.createTopUp(body: body, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func updateTopUp(id: String, _ body: UpdateTopUpRequest, onSuccess: @escaping () -> Void) {
        isSaving = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminCaravanService.shared.updateTopUp(id: id, body: body, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func deleteTopUp(id: String, onSuccess: @escaping () -> Void) {
        isSaving = true
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminCaravanService.shared.deleteTopUp(id: id, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    // MARK: - Caravan Items
    func loadCaravanItems(refresh: Bool = false) {
        if refresh { caravanItemsCursor = nil }
        isCaravanItemsLoading = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminCaravanService.shared.getCaravanItems(cursor: self.caravanItemsCursor, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isCaravanItemsLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] response in
                if refresh { self?.caravanItems = response.data }
                else { self?.caravanItems.append(contentsOf: response.data) }
                self?.caravanItemsCursor = response.cursor
            }
            .store(in: &cancellables)
    }

    func createCaravanItem(_ body: CreateCaravanItemRequest, onSuccess: @escaping () -> Void) {
        isSaving = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminCaravanService.shared.createCaravanItem(body: body, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func updateCaravanItem(id: String, _ body: UpdateCaravanItemRequest, onSuccess: @escaping () -> Void) {
        isSaving = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminCaravanService.shared.updateCaravanItem(id: id, body: body, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func deleteCaravanItem(id: String, onSuccess: @escaping () -> Void) {
        isSaving = true
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminCaravanService.shared.deleteCaravanItem(id: id, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }
}
