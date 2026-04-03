import Foundation
import Combine

@MainActor
final class AdminNotificationsViewModel: ObservableObject {
    @Published var campaigns: [AdminNotificationCampaign] = []
    @Published var templates: [AdminNotificationTemplate] = []
    @Published var deliveries: [AdminNotificationDelivery] = []
    @Published var selectedCampaign: AdminNotificationCampaign?
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    func loadCampaigns() {
        isLoading = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminNotificationService.shared.getCampaigns(bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { [weak self] response in self?.campaigns = response.data }
            .store(in: &cancellables)
    }

    func loadCampaignDetail(id: String) {
        isLoading = true
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminNotificationService.shared.getCampaign(id: id, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { [weak self] response in self?.selectedCampaign = response.data }
            .store(in: &cancellables)
    }

    func createCampaign(_ body: CreateCampaignRequest, onSuccess: @escaping () -> Void) {
        isSaving = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminNotificationService.shared.createCampaign(body: body, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func executeCampaign(id: String, onSuccess: @escaping (String) -> Void) {
        isSaving = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminNotificationService.shared.executeCampaign(id: id, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { response in onSuccess(response.message ?? "Done") }
            .store(in: &cancellables)
    }

    func loadTemplates() {
        isLoading = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminNotificationService.shared.getTemplates(bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { [weak self] response in self?.templates = response.data }
            .store(in: &cancellables)
    }

    func createTemplate(_ body: CreateTemplateRequest, onSuccess: @escaping () -> Void) {
        isSaving = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminNotificationService.shared.createTemplate(body: body, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func createVariant(templateId: String, _ body: CreateVariantRequest, onSuccess: @escaping () -> Void) {
        isSaving = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminNotificationService.shared.createVariant(templateId: templateId, body: body, bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { _ in onSuccess() }
            .store(in: &cancellables)
    }

    func loadDeliveries() {
        isLoading = true; errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in AdminNotificationService.shared.getDeliveries(bearerToken: token).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion { self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage }
            } receiveValue: { [weak self] response in self?.deliveries = response.data }
            .store(in: &cancellables)
    }
}
