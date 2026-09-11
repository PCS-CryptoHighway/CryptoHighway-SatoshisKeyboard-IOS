//
//  WitnessViewModel.swift
//  CryptoHighway
//
//  THE WITNESS — yaprağın okuma durumu (F21.6). `ShowcaseViewModel` ile aynı
//  token/Combine deseni; tek fark: bu model HİÇBİR ŞEY YAZMAZ.
//
import Combine
import Foundation

final class WitnessViewModel: ObservableObject {
    @Published var zarf: WitnessEnvelope? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private var cancellables = Set<AnyCancellable>()

    func oku(username: String) {
        isLoading = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                WitnessService.shared.read(username: username, bearerToken: token)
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
                self?.zarf = response.data
            }
            .store(in: &cancellables)
    }
}
