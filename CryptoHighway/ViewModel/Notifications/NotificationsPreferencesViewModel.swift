//
//  NotificationsPreferencesViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.01.2026.
//

import Foundation
import Combine

final class NotificationsPreferencesViewModel: ObservableObject {
    @Published var isGetUserNotificationsPreferencesLoading: Bool = false
    @Published var isGetUserNotificationsPreferencesError: String? = nil
    @Published var notificationsPreferences: NotificationsPreferencesData? = nil
    
    @Published var createOrUpdateNotificationsPreferencesError: String? = nil
    @Published var createOrUpdateNotificationsPreferencesLoading: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    func getUserNotificationsPreferences(onSuccess: (() -> Void)? = nil, onFailure: ((String) -> Void)? = nil) {
        isGetUserNotificationsPreferencesLoading = true
        isGetUserNotificationsPreferencesError = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                NotificationsPreferencesService.shared.getUserNotificationsPreferences(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isGetUserNotificationsPreferencesLoading = false
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.isGetUserNotificationsPreferencesError = appError.localizedDescription
                    // 🔴 İKİZ KURALI — 2026-09-15.
                    //
                    // Bu dosya YAZMA yolunu 2026-08-17'de tam bu gerekçeyle
                    // düzeltmişti: *"sessizlik arayüzü YALANCI yapıyordu"*.
                    // OKUMA yolu atlanmıştı ve kusuru DAHA AĞIR: tercihler
                    // hiç yüklenemezse anahtarlar VARSAYILAN konumda çizilir
                    // ve oyuncu ilk kareden itibaren KENDİ ayarı sanır.
                    // Yazma hatası bir işlemi kaybettirir; okuma hatası
                    // baştan yanlış bir durum İDDİA EDER.
                    onFailure?(appError.localizedDescription)
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.notificationsPreferences = resp.data
            }
            .store(in: &cancellables)
    }
    
    /// ⚠ `onFailure` EKLENDİ — SESSİZLİK ARAYÜZÜ YALANCI YAPIYORDU (2026-08-17).
    ///
    /// Denetim: başarısızlıkta yalnız `createOrUpdateNotificationsPreferencesError`
    /// set ediliyordu ve o alan HİÇBİR view'da okunmuyordu. Ama toggle
    /// `@State` ve ANINDA çevriliyor (`NotificationsSettingsView:81`
    /// `.onChange` ile kaydediliyor) — yani istek düşünce:
    ///   • hiçbir şey söylenmiyor,
    ///   • toggle YENİ konumda kalıyor,
    ///   • yani arayüz SUNUCUDA OLMAYAN bir durumu iddia ediyor.
    /// Sonraki açılışta gerçek değer yüklenince ayar kendiliğinden geri
    /// dönüyor ve oyuncu sebebini ASLA öğrenmiyor. Bu sessiz bir hata değil,
    /// DÜRÜSTLÜK ihlalidir (T4) ve çıkmazdır (T10).
    func createOrUpdateNotificationsPreferences(pushEnabled: Bool, locale: String, timezone: String, allowedTopics: [String], onSuccess: (()-> Void)? = nil, onFailure: ((String) -> Void)? = nil) {
        createOrUpdateNotificationsPreferencesError = nil
        createOrUpdateNotificationsPreferencesLoading = true
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                NotificationsPreferencesService.shared.createOrUpdateNotificationsPreferences(pushEnabled: pushEnabled, locale: locale, timezone: timezone, allowedTopics: allowedTopics, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.createOrUpdateNotificationsPreferencesLoading = false
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.createOrUpdateNotificationsPreferencesError = appError.localizedDescription
                    onFailure?(appError.localizedMessage)
                }
            } receiveValue: { _ in
                //
            }
            .store(in: &cancellables)
    }
    
}
