//
//  SignalViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.11.2025.
//

import Foundation
import Combine

final class SignalViewModel: ObservableObject {
    @Published var signalData: SignalData?
    @Published var signalError: String?
    @Published var isSignalLoading: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    func getCurrentSignal(forceRefresh:Bool = false, onSuccess:(()->Void)?=nil){
        signalError = nil
        isSignalLoading = true
        
        SignalRepository.shared.fetchCurrentSignal(forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isSignalLoading = false
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.signalError = appError.localizedMessage
                }
            } receiveValue: { [weak self] resp in
                self?.signalData = resp
            }
            .store(in: &cancellables)
    }
}
