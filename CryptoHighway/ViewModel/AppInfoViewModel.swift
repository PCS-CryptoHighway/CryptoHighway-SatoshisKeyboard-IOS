//
//  AppInfoViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.12.2025.
//

import Foundation
import Combine

final class AppInfoViewModel: ObservableObject {
    
    @Published var getAppInfoLoading: Bool = false
    @Published var getAppInfoError: String? = nil
    @Published var appInfo: AppInfo?
    
    private var cancellables = Set<AnyCancellable>()
    
    //MARK: Get App Info
    func getAppInfo(onSuccess: (()-> Void)? = nil) {
        getAppInfoLoading = true
        getAppInfoError = nil
        
        AppInfoService.shared.getAppInfo()
            .mapError { $0 as Error }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.getAppInfoLoading = false
                self.getAppInfoError = nil
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.getAppInfoError = appError.localizedDescription
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.appInfo = resp.data
            }
            .store(in: &cancellables)
    }
}
