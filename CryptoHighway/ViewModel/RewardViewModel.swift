//
//  RewardViewModel.swift
//  CryptoHighway
//

import Combine
import Foundation

final class RewardViewModel: ObservableObject {
    @Published var campaigns: [RewardCampaign] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private var cancellables = Set<AnyCancellable>()

    var activeCampaigns: [RewardCampaign] {
        campaigns.filter { $0.isActive }
    }

    func fetchCampaigns() {
        isLoading = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                RewardService.shared.getCampaigns(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.errorMessage = appError.localizedDescription
                }
            } receiveValue: { [weak self] response in
                self?.campaigns = response.data
            }
            .store(in: &cancellables)
    }
}
