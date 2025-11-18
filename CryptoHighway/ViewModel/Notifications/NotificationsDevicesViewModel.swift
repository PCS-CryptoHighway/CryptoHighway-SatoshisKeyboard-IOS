//
//  NotificationsDevicesViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.11.2025.
//

import Combine
import Foundation

final class NotificationsDevicesViewModel: ObservableObject {
    @Published var isRegistering: Bool = false
    @Published var errorMessage: String? = nil
    @Published var registeredDevice: NotificationsDeviceData? = nil

    private var cancellables = Set<AnyCancellable>()

    func registerCurrentDevice() {
        guard !isRegistering else { return }

        isRegistering = true
        errorMessage = nil

        let locale = Locale.current.identifier
        let timezone = TimeZone.current.identifier
        let appVersion =
            Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
            ?? "1.0"

        let authService = FirebaseAuthService.shared

        Publishers.Zip(
            authService.getTokenAsync(),
            authService.getDeviceToken()
        )
        .flatMap { bearerToken, fcmToken in
            NotificationsDevicesService.shared.createDeviceToken(
                bearerToken: bearerToken,
                fcmToken: fcmToken,
                locale: locale,
                timezone: timezone,
                appVersion: appVersion
            )
        }
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self else {return}
            self.isRegistering = false
            if case .failure(let error) = completion {
                self.errorMessage = error.localizedDescription
            }
        } receiveValue: { [weak self] response in
            self?.registeredDevice = response.data
        }
        .store(in: &cancellables)

    }
}
