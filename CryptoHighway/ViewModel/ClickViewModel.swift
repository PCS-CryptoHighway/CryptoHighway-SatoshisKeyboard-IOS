//
//  ClickViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.12.2025.
//

import Combine
import Foundation

final class ClickViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var isClickError: String?

    private var cancellables = Set<AnyCancellable>()

    func click(onSuccess: (()->Void)? = nil) {
        isLoading = true
        isClickError = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                ClickService.shared.click(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                self.isClickError = nil
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.isClickError = appError.localizedDescription
                }
            } receiveValue: { _ in
                //
            }
            .store(in: &cancellables)

    }
}
