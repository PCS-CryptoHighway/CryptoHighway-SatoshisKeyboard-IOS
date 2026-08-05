//
//  AvatarViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.12.2025.
//

import Foundation
import Combine

final class AvatarViewModel: ObservableObject {
    // MARK: - States
    @Published var avatars: [AvatarData] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Intent(s)
    
    func loadAvatars(kind: String, forceRefresh: Bool = false) {
        // Eğer zaten yükleniyorsa ve force refresh değilse durdurabiliriz.
        // Ancak Repository debounce yapıyor, burada UI state'i yönetelim.
        isLoading = true
        errorMessage = nil
        
        AvatarRepository.shared.fetchAvatars(kind: kind, forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false
                
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    // Kayıt hunisinin sondan bir önceki adımı: buradaki hata
                    // ekranda hiç görünmüyordu ve sunucuya da raporlanmıyordu.
                    AuthTelemetry.shared.report(.avatarList, error: error)
                    self.errorMessage = AuthViewModel.funnelMessage(
                        .avatarList, error)
                }
            } receiveValue: { [weak self] items in
                guard let self = self else { return }
                self.avatars = items
            }
            .store(in: &cancellables)
    }
    
    // Seçili avatarı yönetmek isterseniz:
    @Published var selectedAvatar: AvatarData?
    
    func selectAvatar(_ avatar: AvatarData) {
        selectedAvatar = avatar
    }
}
