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
    
    func getUserWallet(forceRefresh: Bool = false){
        isLoading = true
        errorMessage = nil
        
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else{
            self.errorMessage = "User not logged in"
            self.isLoading = false
            return
        }
        
        UserRepository.shared.fetchUserWallet(userId: userId, forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else {return}
                self.isLoading = false
                if case .failure(let error) = completion {
                    self.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] wallet in
                self?.wallet = wallet
            }
            .store(in: &cancellables)
        
    }
    
    func getUserItems(forceRefresh: Bool = false){
        isLoading = true
        errorMessage = nil
        
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.errorMessage = "User not logged in"
            self.isLoading = false
            return
        }
        
        UserRepository.shared.fetchUserItemsFirstPage(userId: userId, limit: 20, forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    self.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] items in
                self?.userItems = items
            }
            .store(in: &cancellables)
    }
    
    nonisolated func cancelAllRequests() {
        // cancellables'a doğrudan erişemeyiz, Task kullanmalıyız
        Task { @MainActor [weak self] in
            self?.cancellables.forEach { $0.cancel() }
            self?.cancellables.removeAll()
        }
    }

    // deinit'te artık güvenle çağırabilirsiniz
    deinit {
        cancelAllRequests()
    }
}

