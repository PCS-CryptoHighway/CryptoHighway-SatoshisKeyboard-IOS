import Foundation
import Combine

@MainActor
final class AdminRewardsViewModel: ObservableObject {
    @Published var configs: [AdminRewardConfig] = []
    @Published var distributions: [AdminRewardDistribution] = []
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    func loadConfigs() {
        isLoading = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminRewardsService.shared.getRewardConfigs(bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { [weak self] response in self?.configs = response.data }
            .store(in: &cancellables)
    }

    func loadDistributions() {
        isLoading = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminRewardsService.shared.getDistributions(bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { [weak self] response in self?.distributions = response.data }
            .store(in: &cancellables)
    }

    func createConfig(_ body: CreateRewardConfigRequest, onSuccess: @escaping () -> Void) {
        isSaving = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminRewardsService.shared.createRewardConfig(body: body, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func distributeManual(_ body: ManualDistributionRequest, onSuccess: @escaping (Int) -> Void) {
        isSaving = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminRewardsService.shared.distributeManual(body: body, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { response in onSuccess(response.distributedCount ?? 0) }
            .store(in: &cancellables)
    }
}
