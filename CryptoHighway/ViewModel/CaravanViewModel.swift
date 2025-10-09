//
//  CaravanViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 24.09.2025.
//

import Foundation
import Combine

final class CaravanViewModel: ObservableObject{
    @Published var items: [CaravanItem] = []
    @Published var nextCursor: String? = nil
    
    private var cancellables = Set<AnyCancellable>()
    
    ///State
    @Published var isLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    @Published var errorMessage: String? = nil
    
    func getCurrentCaravanRotation(){
        isLoading = true
        errorMessage = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                CaravanService.shared.getCurrentCaravanRotation(limit: 10, cursor: nil, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else {return}
                self.isLoading = false
                switch completion{
                case .finished:
                    break
                case .failure(let error): self.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                guard let self = self else {return}
                self.items = response.data ?? []
                self.nextCursor = response.cursor
            }
            .store(in: &cancellables)
    }
    
    ///Sonraki caravan rotation için cursor ile
    func loadMoreCaravanRotation(){
        guard let cursor = nextCursor, !cursor.isEmpty, !isLoadingMore else {return}
        
        isLoading = true
        errorMessage = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                CaravanService.shared.getCurrentCaravanRotation(limit: 10, cursor: cursor, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else {return}
                self.isLoadingMore = false
                switch completion {
                case .finished:
                    break
                case .failure(let error): self.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                guard let self = self else {return}
                if let newItems = response.data{
                    self.items.append(contentsOf: newItems)
                }
                self.nextCursor = response.cursor
            }
            .store(in: &cancellables)

    }
    
}
