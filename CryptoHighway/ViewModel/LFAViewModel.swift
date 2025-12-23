//
//  LFAViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import Combine
import Foundation

final class LFAViewModel: ObservableObject {
    //MARK: Get LFA Items States
    @Published var items: [LFAGameItem] = []
    @Published var getLfaIsLoading: Bool = false
    @Published var getLfaItemsError: String? = nil

    //MARK: Combo Claims States
    @Published var comboClaimsLoading: Bool = false
    @Published var comboClaimsError: String? = nil

    //MARK: Submit Score States
    @Published var submitScoreLoading: Bool = false
    @Published var submitScoreError: String? = nil
    
    //MARK: Get LFA User Stats
    @Published var lfaUserStatsLoading: Bool = false
    @Published var lfaUserStatsError: String? = nil
    @Published var lfaUserStats: LFAStats?

    private var cancellables = Set<AnyCancellable>()

    func getLfaItems(onSucces: (() -> Void)? = nil) {
        getLfaIsLoading = true
        getLfaItemsError = nil

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.getLfaItemsError = "User not logged in."
            return
        }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.getLFAItems(
                    userId: userId,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.getLfaIsLoading = false
                self.getLfaItemsError = nil
                switch completion {
                case .finished:
                    onSucces?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.getLfaItemsError = appError.localizedDescription
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.items = resp.data
            }
            .store(in: &cancellables)
    }

    func comboClaims(combo: Int, onSuccess: (() -> Void)? = nil) {
        comboClaimsLoading = true
        comboClaimsError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.comboClaims(combo: combo, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.comboClaimsLoading = false
                self.comboClaimsError = nil
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.comboClaimsError = appError.localizedDescription
                }
            } receiveValue: { _ in
                //
            }
            .store(in: &cancellables)
    }
    
    func sumbitScore(score: Int, mr: Double, onSuccess: (()->Void)? = nil){
        submitScoreLoading = true
        submitScoreError = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.submitScore(score: score, mr: mr, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.submitScoreLoading = false
                self.submitScoreError = nil
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.submitScoreError = appError.localizedDescription
                }
            } receiveValue: { _ in
                //
            }
            .store(in: &cancellables)
    }
    
    func getLFAUserStats(onSuccess: (()->Void)? = nil){
        lfaUserStatsLoading = true
        lfaUserStatsError = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.getLfaUserStats(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.lfaUserStatsLoading = false
                self.lfaUserStatsError = nil
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.lfaUserStatsError = appError.localizedDescription
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.lfaUserStats = resp.data
            }
            .store(in: &cancellables)
    }
    
}
