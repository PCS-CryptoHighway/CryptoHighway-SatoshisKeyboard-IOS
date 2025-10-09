//
//  UserViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.09.2025.
//

import Foundation
import Combine

final class UserViewModel: ObservableObject{
    @Published var wallet: UserWallet? = nil
    @Published var userItems: [UserItem] = []
    
    private var cancellables = Set<AnyCancellable>()
    
    ///State
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    func getUserWallet(){
        isLoading = true
        errorMessage = nil
        
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else{
            self.errorMessage = "User not logged in"
            return
        }
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError{$0 as Error}
            .flatMap{ token in
                UserService.shared.getUserWallet(userId: userId, bearerToken: token)
                    .mapError{$0 as Error}
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else {return}
                self.isLoading = false
                switch completion {
                case .finished:
                    break
                case .failure(let error): self.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                guard let self = self else {return}
                self.wallet = response.data
            }
            .store(in: &cancellables)

    }
    
    func getUserItems(){
        isLoading = true
        errorMessage = nil
        
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.errorMessage = "User not logged in"
            return
        }
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError{$0 as Error}
            .flatMap { token in
                UserService.shared.getUserItems(userId: userId, bearerToken: token, limit: 20)
                    .mapError{$0 as Error}
            }
            .receive(on: DispatchQueue.main)
            .sink{ [weak self] completion in
                guard let self = self else {return}
                self.isLoading = false
                switch completion {
                case .finished:
                    break
                case .failure(let error): self.errorMessage = error.localizedDescription
                }
                
            }receiveValue: { [weak self] response in
                guard let self = self else {return}
                self.userItems = response.data
            }
            .store(in: &cancellables)
    }
}

