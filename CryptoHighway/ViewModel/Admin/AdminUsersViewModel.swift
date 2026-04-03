import Foundation
import Combine

@MainActor
final class AdminUsersViewModel: ObservableObject {
    @Published var users: [AdminUser] = []
    @Published var selectedUser: AdminUser?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchQuery = ""
    @Published var cursor: String?

    private var cancellables = Set<AnyCancellable>()
    private var searchCancellable: AnyCancellable?

    func setupSearch() {
        searchCancellable = $searchQuery
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] _ in
                self?.cursor = nil
                self?.loadUsers(refresh: true)
            }
    }

    func loadUsers(refresh: Bool = false) {
        if refresh { cursor = nil }
        isLoading = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminUsersService.shared.getUsers(search: self.searchQuery.isEmpty ? nil : self.searchQuery, cursor: self.cursor, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { [weak self] response in
                if refresh { self?.users = response.data }
                else { self?.users.append(contentsOf: response.data) }
                self?.cursor = response.cursor
            }
            .store(in: &cancellables)
    }

    func loadUserDetail(id: String) {
        isLoading = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminUsersService.shared.getUser(id: id, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { [weak self] response in self?.selectedUser = response.data }
            .store(in: &cancellables)
    }
}
