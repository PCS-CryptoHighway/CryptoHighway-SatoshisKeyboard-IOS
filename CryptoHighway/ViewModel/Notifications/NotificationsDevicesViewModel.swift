//
//  NotificationsDevicesViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.11.2025.
//

import Combine
import Foundation
import UIKit
import UserNotifications

final class NotificationsDevicesViewModel: ObservableObject {
    @Published var isRegistering: Bool = false
    @Published var errorMessage: String? = nil
    @Published var registeredDevice: NotificationsDeviceData? = nil

    private var cancellables = Set<AnyCancellable>()

    func requestPermissionAndRegister() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            
            // DİKKAT: Burası background thread'dir.
            // UI veya @Published değişikliği yapacak bir fonksiyona gitmeden önce
            // Main Thread'e geçmelisin.

            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                
                // 1. Durumu kontrol et
                switch settings.authorizationStatus {
                case .notDetermined:
                    // Hiç sorulmamış -> İzin İste
                    self.askForPermission() // askForPermission içinde de async var, sorun yok.

                case .authorized, .provisional, .ephemeral:
                    // Zaten izin verilmiş -> Direkt Backend'e kaydet
                    UIApplication.shared.registerForRemoteNotifications()
                    self.registerCurrentDevice()  // ARTIK GÜVENLİ (Main thread içindeyiz)

                case .denied:
                    print("Kullanıcı bildirim iznini reddetmiş.")

                @unknown default:
                    break
                }
            }
        }
    }

    private func askForPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [
            .alert, .badge, .sound,
        ]) { granted, error in
            
            // Burası da background thread'dir. Main'e geçiyoruz:
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                
                if granted {
                    print("İzin verildi!")
                    UIApplication.shared.registerForRemoteNotifications()
                    
                    // İzin verildikten hemen sonra backend kaydını başlat
                    self.registerCurrentDevice() // ARTIK GÜVENLİ
                } else {
                    print("İzin reddedildi: \(String(describing: error))")
                }
            }
        }
    }

    func registerCurrentDevice() {
        // Artık burası Main Thread'de çağrıldığı için hata vermez.
        guard !isRegistering else { return }

        isRegistering = true // Hata buradaydı, şimdi düzeldi.
        errorMessage = nil

        let locale = Locale.current.identifier.replacingOccurrences(of: "_", with: "-")
        let timezone = TimeZone.current.identifier
        let appVersion =
            Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
            ?? "1.0"

        let authService = FirebaseAuthService.shared

        Publishers.Zip(
            authService.getTokenAsync(),
            authService.getDeviceToken()
        )
        // Combine akışında delay ve retry eklemiştik (önceki konuşmadan), burası aynen kalabilir.
        // Eğer o kodu sildiysen tekrar eklemeni öneririm.
        .flatMap { bearerToken, fcmToken in
            NotificationsDevicesService.shared.createDeviceToken(
                bearerToken: bearerToken,
                fcmToken: fcmToken,
                locale: locale,
                timezone: timezone,
                appVersion: appVersion
            )
        }
        .receive(on: DispatchQueue.main) // Sonuç zaten main thread'e düşüyor, burası doğru.
        .sink { [weak self] completion in
            guard let self else { return }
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
