import Foundation
import Combine

@MainActor
final class AdminSubscriptionsViewModel: ObservableObject {
    @Published var plans: [AdminSubscriptionPlan] = []
    @Published var userSubscriptions: [AdminUserSubscription] = []
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    func loadPlans() {
        isLoading = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminSubscriptionService.shared.getPlans(bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { [weak self] response in self?.plans = response.data }
            .store(in: &cancellables)
    }

    func createPlan(_ body: CreateSubscriptionPlanRequest, onSuccess: @escaping () -> Void) {
        isSaving = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminSubscriptionService.shared.createPlan(body: body, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func loadUserSubscriptions(search: String? = nil) {
        isLoading = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminSubscriptionService.shared.getUserSubscriptions(search: search, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { [weak self] response in self?.userSubscriptions = response.data }
            .store(in: &cancellables)
    }

    func cancelSubscription(id: String, onSuccess: @escaping () -> Void) {
        isSaving = true
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminSubscriptionService.shared.cancelUserSubscription(id: id, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }
}
