//
//  PnlStatsViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.02.2026.
//

import Foundation
import Combine

final class PnlStatsViewModel: ObservableObject {
    @Published var pnlStats: GetPnlStatsResponse?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    @Published var pnlAnalysis: GetPnlAnalysisResponse?
    @Published var isLoadingPnlAnalysis: Bool = false
    @Published var errorMessagePnlAnalysis: String?
    
    private var cancellables = Set<AnyCancellable>()
    /// X162: `.gameActionPerformed` bir eylemde birkaç kez yayılır ve üst üste
    /// okuma çıkarır; yalnız EN SON çıkan okumanın yanıtı (ve bitişi) yazar.
    private var sira = SKYanitSirasi()

    init() {
        subscribeToGameActions()
    }

    /// 2026-05-02 — Position close/realize sonrası PnL stats (24h/7d
    /// percentage + analysis) eski kalıyordu; sadece view mount'ta refresh
    /// oluyordu. `gameActionPerformed` notification'ına abone — her game
    /// action sonrası stats + analysis fresh çekilir.
    private func subscribeToGameActions() {
        NotificationCenter.default.publisher(for: .gameActionPerformed)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.getPnlStats()
                self?.getPnlAnalysis()
            }
            .store(in: &cancellables)
    }

    func getPnlStats(onSuccess: (()->Void)? = nil) {
        let n = sira.basla("stats")
        isLoading = true
        errorMessage = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                PnlStatsService.shared.getPnlStats(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self, self.sira.yazar("stats", n) else { return }
                self.isLoading = false
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.errorMessage = appError.localizedDescription
                }
            } receiveValue: { [weak self] resp in
                guard let self, self.sira.yazar("stats", n) else { return }
                self.pnlStats = resp
            }
            .store(in: &cancellables)

    }
    
    func getPnlAnalysis(onSuccess: (()->Void)? = nil) {
        let n = sira.basla("analysis")
        isLoadingPnlAnalysis = true
        errorMessagePnlAnalysis = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                PnlStatsService.shared.getPnlAnalysis(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self, self.sira.yazar("analysis", n) else { return }
                self.isLoadingPnlAnalysis = false
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.errorMessagePnlAnalysis = appError.localizedDescription
                }
            } receiveValue: { [weak self] resp in
                guard let self, self.sira.yazar("analysis", n) else { return }
                self.pnlAnalysis = resp
            }
            .store(in: &cancellables)
    }
}
