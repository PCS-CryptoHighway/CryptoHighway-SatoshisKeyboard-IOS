//
//  TycoonViewModel.swift
//  CryptoHighway
//

import Combine
import Foundation

final class TycoonViewModel: ObservableObject {
    @Published var harvestResult: TycoonHarvestResult? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showResult: Bool = false

    private var cancellables = Set<AnyCancellable>()

    func claimPassiveHarvest() {
        isLoading = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                TycoonService.shared.claimPassiveHarvest(bearerToken: token)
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
                guard let self else { return }
                self.harvestResult = response.result
                if response.result.claimed {
                    self.showResult = true
                    // Passive P1X claim — soft success chime + light haptic
                    // for steady-yield satisfaction (vs rare for forge).
                    SFXManager.shared.play(.success, haptic: .successPop)
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                }
            }
            .store(in: &cancellables)
    }
}
