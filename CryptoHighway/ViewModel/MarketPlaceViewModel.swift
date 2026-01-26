//
//  MarketPlaceViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.01.2026.
//

import SwiftUI
import Combine

class MarketPlaceViewModel: ObservableObject {
    @Published var pairs: [PairData] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    private let repository = MarketPlaceRepository.shared
    
    func getPairs(onSuccess: (() -> Void)? = nil) {
        isLoading = true
        errorMessage = nil
        repository.getPairs()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    self.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] data in
                guard let self else { return }
                self.pairs = data
                // Callback'i receiveValue içinde çağır ki pairs set edildikten sonra çalışsın
                onSuccess?()
            }
            .store(in: &cancellables)
    }
}
