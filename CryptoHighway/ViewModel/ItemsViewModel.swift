//
//  ItemsViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 29.12.2025.
//

import Foundation
import Combine

final class ItemsViewModel: ObservableObject {
    
    @Published var getItemsByIdLoading: Bool = false
    @Published var getItemsByIdError: String? = nil
    @Published var item: Item?
    
    private var cancellables = Set<AnyCancellable>()
    
    func getItemsById(id: String, onSuccess:(()->Void)? = nil){
        getItemsByIdLoading = true
        getItemsByIdError = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap{ token in
                ItemsService.shared.getItemsById(id: id, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.getItemsByIdError = nil
                self.getItemsByIdLoading = false
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.getItemsByIdError = appError.localizedDescription
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.item = resp.data
            }
            .store(in: &cancellables)
    }
}
