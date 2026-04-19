//
//  SubscriptionStatusViewModel.swift
//  CryptoHighway
//

import Combine
import Foundation

final class SubscriptionStatusViewModel: ObservableObject {
    @Published var subscription: ActiveSubscription? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private var cancellables = Set<AnyCancellable>()

    var hasActiveSubscription: Bool {
        subscription?.isActive ?? false
    }

    func fetchActiveSubscription() {
        isLoading = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SubscriptionStatusService.shared.getActiveSubscription(bearerToken: token)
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
                self?.subscription = response.data
            }
            .store(in: &cancellables)
    }
}
