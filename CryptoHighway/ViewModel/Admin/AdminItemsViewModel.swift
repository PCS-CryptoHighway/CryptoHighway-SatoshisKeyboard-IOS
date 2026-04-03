import Foundation
import Combine

@MainActor
final class AdminItemsViewModel: ObservableObject {
    @Published var items: [AdminItem] = []
    @Published var categories: [AdminCategory] = []
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    func loadItems() {
        isLoading = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminCatalogService.shared.getItems(bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { [weak self] response in self?.items = response.data }
            .store(in: &cancellables)
    }

    func loadCategories() {
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminCatalogService.shared.getCategories(bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { [weak self] response in self?.categories = response.data }
            .store(in: &cancellables)
    }

    func createItem(_ body: CreateAdminItemRequest, onSuccess: @escaping () -> Void) {
        isSaving = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminCatalogService.shared.createItem(body: body, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func updateItem(id: String, _ body: UpdateAdminItemRequest, onSuccess: @escaping () -> Void) {
        isSaving = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminCatalogService.shared.updateItem(id: id, body: body, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func deleteItem(id: String, onSuccess: @escaping () -> Void) {
        isSaving = true
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminCatalogService.shared.deleteItem(id: id, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func createCategory(_ body: CreateCategoryRequest, onSuccess: @escaping () -> Void) {
        isSaving = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminCatalogService.shared.createCategory(body: body, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func deleteCategory(id: String, onSuccess: @escaping () -> Void) {
        isSaving = true
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminCatalogService.shared.deleteCategory(id: id, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }
}
