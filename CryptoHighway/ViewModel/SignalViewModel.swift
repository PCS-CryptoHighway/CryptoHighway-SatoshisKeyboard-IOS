//
//  SignalViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.11.2025.
//

import Combine
import Foundation

final class SignalViewModel: ObservableObject {
    @Published var signalData: SignalData?
    @Published var signalError: String?
    @Published var isSignalLoading: Bool = false

    // Pagination yönetimi için private değişkenler
    private var nextCursor: String? = nil
    private let limit: Int = 20  // Sayfa başı eleman sayısı

    //Apply Button States
    @Published var isApplyLoading: Bool = false
    @Published var applyError: String?

    private var cancellables = Set<AnyCancellable>()

    func getCurrentSignal(
        forceRefresh: Bool = false,
        onSuccess: (() -> Void)? = nil
    ) {
        signalError = nil
        isSignalLoading = true

        SignalRepository.shared.fetchCurrentSignal(forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isSignalLoading = false
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.signalError = appError.localizedMessage
                }
            } receiveValue: { [weak self] resp in
                self?.signalData = resp
            }
            .store(in: &cancellables)
    }

    func applySignal(onSuccess: (() -> Void)? = nil) {
        isApplyLoading = true
        applyError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.applySignal(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isApplyLoading = false
                self.applyError = nil
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.applyError = appError.localizedMessage
                    print("Apply Signal Error: \(appError)")
                }
            } receiveValue: { _ in
                //
            }
            .store(in: &cancellables)
    }
}
