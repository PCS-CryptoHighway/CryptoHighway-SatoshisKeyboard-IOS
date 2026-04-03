import Foundation
import Combine

@MainActor
final class AdminGamesViewModel: ObservableObject {
    @Published var games: [AdminGame] = []
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    func loadGames() {
        isLoading = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminCatalogService.shared.getGames(bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { [weak self] response in self?.games = response.data }
            .store(in: &cancellables)
    }

    func createGame(_ body: CreateGameRequest, onSuccess: @escaping () -> Void) {
        isSaving = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminCatalogService.shared.createGame(body: body, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func updateGame(id: String, _ body: UpdateGameRequest, onSuccess: @escaping () -> Void) {
        isSaving = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminCatalogService.shared.updateGame(id: id, body: body, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func deleteGame(id: String, onSuccess: @escaping () -> Void) {
        isSaving = true
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminCatalogService.shared.deleteGame(id: id, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }
}
