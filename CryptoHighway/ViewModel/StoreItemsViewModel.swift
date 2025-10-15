//
//  StoreItemsViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 23.09.2025.
//

import Foundation
import Combine

final class StoreItemsViewModel: ObservableObject {
    @Published var items: [StoreItem] = []
    @Published var nextCursor: String? = nil
    @Published var bidStoreItems: [BidStoreItem] = []
    
    private var cancellables = Set<AnyCancellable>()
    
    ///State
    @Published var isLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    @Published var errorMessage: String? = nil
    @Published var bidStoreError: String? = nil
    @Published var buyStoreError: String? = nil
    
    
    /// İlk yüklemede cursor kullanılmaz
    func getStoreItems(searchText: String? = nil, sort: String? = nil){
        isLoading = true
        errorMessage = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                // İlk çağırımda cursor = nil
                StoreItemsService.shared.getStoreItems(limit: 10, bearerToken: token, cursor: nil, searchText: searchText, sort: sort)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink{ [weak self] completion in
                guard let self = self else {return}
                self.isLoading = false
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                guard let self = self else {return}
                self.items = response.data ?? []
                self.nextCursor = response.cursor
            }
            .store(in: &cancellables)
    }
    
    /// Sonraki sayfaları yüklemek için cursor kullanılır
    func loadMoreItems(searchText: String? = nil) {
        guard let cursor = nextCursor, !cursor.isEmpty, !isLoadingMore else { return }
        
        isLoadingMore = true
        errorMessage = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                // Sonraki çağırımlarda cursor kullanılır
                StoreItemsService.shared.getStoreItems(limit: 10, bearerToken: token, cursor: cursor, searchText: searchText)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink{ [weak self] completion in
                guard let self = self else {return}
                self.isLoadingMore = false
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                guard let self = self else {return}
                // Yeni itemları mevcut listeye ekle
                if let newItems = response.data {
                    self.items.append(contentsOf: newItems)
                }
                self.nextCursor = response.cursor
            }
            .store(in: &cancellables)
    }
    
    /// Listeyi yeniden yükler (refresh)
    func refreshItems(searchText: String? = nil, sort: String? = nil) {
        // Cursor'u sıfırla ve baştan yükle
        nextCursor = nil
        getStoreItems(searchText: searchText, sort: sort)
    }
    
    //MARK: Buy Store Item
    func buyStoreItem(id: String, onSuccess: (()-> Void)? = nil){
        isLoading = false
        buyStoreError = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.buyStoreItem(id: id, bearerToken: token)
                    .mapError {$0 as Error}
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false
                switch completion {
                case .finished:
                    onSuccess?()
                    break
                case .failure(let error): self.buyStoreError = error.localizedDescription
                }
            } receiveValue: { _ in
                
            }
            .store(in: &cancellables)

    }
    
    //MARK: Bid Store Item
    func bidStoreItem(id: String, bid: String, onSuccess: (()-> Void)? = nil){
        isLoading = true
        bidStoreError = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.bidStoreItem(id: id, bid: bid, bearerToken: token)
                    .mapError {$0 as Error}
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else {return}
                self.isLoading = false
                switch completion {
                case .finished:
                    onSuccess?()
                    break
                case .failure(let error): self.bidStoreError = error.localizedDescription
                    print(bidStoreError)
                }
            } receiveValue: { _ in
                print("Success Bid Store Item")
            }
            .store(in: &cancellables)

    }
    
    //MARK: Get User Store Bids
    func getUserStoreBids(onSuccess: (()-> Void)? = nil){
        isLoading = true
        errorMessage = nil
        
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else{
            self.errorMessage = "User not logged in"
            return
        }
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.getUserStoreBids(limit: 20, bearerToken: token, userId: userId)
                    .mapError {$0 as Error}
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
                    self.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                guard let self = self else {return}
                self.bidStoreItems = response.data ?? []
                self.nextCursor = response.cursor
            }
            .store(in: &cancellables)
    }
    
    func deleteStoreItem(id: String, onSuccess:(()->Void)? = nil){
        isLoading = true
        errorMessage = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StoreItemsService.shared.deleteStoreItem(id: id, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else {return}
                self.isLoading = false
                switch completion{
                case .finished:
                    onSuccess?()
                    break
                case .failure(let error): self.errorMessage = error.localizedDescription
                }
            } receiveValue: { _ in
                    print("Deleted")
            }
            .store(in: &cancellables)
    }
    
    func createStoreItem(userItemId: String, price: String, quantity: Int?, note: String?, onSuccess:(()->Void)? = nil){
        isLoading = true
        errorMessage = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error}
            .flatMap { token in
                StoreItemsService.shared.createStoreItem(bearerToken: token, userItemId: userItemId, price: price, quantity: quantity, note: note)
                    .mapError { $0 as Error}
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else {return}
                self.isLoading = false
                switch completion{
                case .finished:
                    onSuccess?()
                case .failure(let error): self.errorMessage = error.localizedDescription
                }
            } receiveValue: { _ in
               
            }
            .store(in: &cancellables)

    }
}
