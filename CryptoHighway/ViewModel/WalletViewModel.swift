//
//  WalletViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.10.2025.
//

import Foundation
import Combine

final class WalletViewModel: ObservableObject {
    private var cancellables = Set<AnyCancellable>()
    
    ///State
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    @Published var solanaWallet: SolanaWallet? = nil
    
    func createChallenge(publicKey: String, provider: String, onSuccess:(()->Void)? = nil){
        isLoading = true
        errorMessage = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError{$0 as Error}
            .flatMap { token in
                WalletService.shared.createChallenge(publicKey: publicKey, provider: provider, bearerToken: token)
                    .mapError{$0 as Error}
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else {return}
                self.isLoading = false
                switch completion {
                case .finished:
                    onSuccess?()
                    break
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.errorMessage = appError.localizedMessage
                }
            } receiveValue: { [weak self] response in
                guard let self = self else {return}
                self.solanaWallet = response.data
            }
            .store(in: &cancellables)
    }
    
    func link(challengeId: String, publicKey: String, signature: String, provider: String, onSuccess:(()->Void)? = nil){
        isLoading = true
        errorMessage = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError{$0 as Error}
            .flatMap { token in
                WalletService.shared.link(challengeId: challengeId, publicKey: publicKey, signature: signature, provider: provider, bearerToken: token)
                    .mapError{$0 as Error}
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else {return}
                self.isLoading = false
                switch completion{
                case .finished:
                    onSuccess?()
                    break
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.errorMessage = appError.localizedMessage
                    print(errorMessage ?? "Unknown error")
                }
            } receiveValue: { [weak self] response in
                guard let self = self else {return}
                print(response.data)
            }
            .store(in: &cancellables)

    }
}
