//
//  AppInfoViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.12.2025.
//

import Combine
import Foundation
import UIKit

final class AppInfoViewModel: ObservableObject {

    @Published var getAppInfoLoading: Bool = false
    @Published var getAppInfoError: String? = nil
    @Published var appInfo: AppInfo?

    var localAppVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
            ?? "Unknown"
    }

    var localBuildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Unknown"
    }

    /// Sürüm satırının TEK gösterim kaynağı: "1.2 (241)".
    /// The Reader'ın bulgusu (2026-08-14): Settings yalnız "1.2" basıyordu —
    /// telefona hangi build'in geldiği AYIRT EDİLEMİYORDU; build ritminin
    /// ("telefona attım, bak") doğrulama zinciri kördü. Build numarası artık
    /// her zaman görünür; Debug kurulumlar "· dev" eki taşır ki kablodan
    /// atılan yerel build ile TestFlight build'i karışmasın.
    var localVersionDisplay: String {
        #if DEBUG
        return "\(localAppVersion) (\(localBuildNumber)) · dev"
        #else
        return "\(localAppVersion) (\(localBuildNumber))"
        #endif
    }

    var localPlatformName: String {
        UIDevice.current.systemName
    }

    private var cancellables = Set<AnyCancellable>()

    //MARK: Get App Info
    func getAppInfo(onSuccess: (() -> Void)? = nil) {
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
