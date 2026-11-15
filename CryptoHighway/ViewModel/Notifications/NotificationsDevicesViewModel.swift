//
//  NotificationsDevicesViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.11.2025.
//

import Combine
import FirebaseAuth
import Foundation
import UIKit
import UserNotifications

final class NotificationsDevicesViewModel: ObservableObject {
    // ═══ ABONESİZ ERİŞİM — TEK GERÇEK KAYNAĞI (2026-08-22 · PK-teknik-02) ═══
    //
    // KUSUR NEYDİ: `MainTabView` kökü bu sınıfa `@EnvironmentObject` ile
    // ABONEYDİ ve dosyadaki TEK kullanımı bir metot çağrısıydı
    // (`requestPermissionAndRegister(onNotDetermined:)`). Üç `@Published`
    // alanının (`isRegistering` · `errorMessage` · `registeredDevice`)
    // hiçbiri kökte okunmuyordu — cihaz kaydı sırasında `isRegistering`
    // iki kez yayın yapıyor ve her yayın 1690 satırlık kökü geçersiz
    // kılıyordu. Ekranda görünen karşılığı: SIFIR.
    //
    // NEDEN BU ÇÖZÜM: metot çağrısı gözlemci olmayı gerektirmez.
    //
    // ⚠ İLK-KAZANIR VE BURADA GERÇEKTEN ÖNEMLİ: bu sınıfın uygulamada İKİ
    // canlı örneği var — `AppCoordinator` (uygulama ömrü, environment'a
    // enjekte edilen) ve `StartView`ın `@StateObject`'i (kayıt akışı).
    // AppCoordinator örneği açılışta, StartView örneği ilk render'da doğar;
    // İLK-KAZANIR olduğu için `shared` HER ZAMAN environment'a enjekte
    // edilen örnektir. Son-kazanır olsaydı auth akışına girildiği anda
    // `shared` sessizce ikinci örneğe kayar, `isRegistering` guard'ı yanlış
    // nesnede tutulurdu.
    private(set) static weak var shared: NotificationsDevicesViewModel?

    @Published var isRegistering: Bool = false
    @Published var errorMessage: String? = nil
    @Published var registeredDevice: NotificationsDeviceData? = nil

    private var cancellables = Set<AnyCancellable>()

    /// X314: bu süreçte sunucuya yazılan son cihaz kaydının anahtarı (`CihazKaydiKapisi.anahtar`).
    private(set) static var sonYazilanKayit: String?

    /// X314 — FCM token geldi (`AppDelegate.messaging(_:didReceiveRegistrationToken:)`).
    /// Kök göründüğünde APNs token henüz yoksa FCM token vermez ve kayıt düşer; token
    /// gelince kayıt BİR KEZ yeniden denenir. İzin mantığı `requestPermissionAndRegister`
    /// ile aynı (yalnız izinli durumlar; izin istenmez); oturum yoksa ya da aynı hesap +
    /// token + dil bu süreçte zaten yazıldıysa istek atılmaz. Yol: `registerCurrentDevice`.
    func fcmTokenGeldi(_ fcmToken: String) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            let izinli: Bool
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral: izinli = true
            default: izinli = false
            }
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                let anahtar = CihazKaydiKapisi.anahtar(
                    uid: FirebaseAuthService.shared.currentUser?.uid,
                    fcmToken: fcmToken,
                    dil: AppLocale.pushLocale()
                )
                guard CihazKaydiKapisi.yenidenDene(
                    anahtar: anahtar, sonYazilan: Self.sonYazilanKayit,
                    izinli: izinli, kayitSuruyor: self.isRegistering
                ) else { return }
                self.registerCurrentDevice()
            }
        }
    }

    init() {
        // Bkz. `shared` başlığı — `nil` kontrolü hem "hiç kaydedilmedi" hem
        // "kaydedilen örnek öldü" hâlini karşılar (`weak` boşalır).
        if Self.shared == nil { Self.shared = self }
    }

    /// ADIM-6 [22] — `onNotDetermined` verilirse .notDetermined'da sistem
    /// diyaloğu YAKILMAZ; karar bağlamlı ön-karta (GUARD THE STREAK)
    /// bırakılır. nil = bugünkü davranış (kartın CTA'sı nil'le çağırır,
    /// Ayarlar'daki kullanıcı-tetikli akış da değişmez).
    func requestPermissionAndRegister(onNotDetermined: (() -> Void)? = nil) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in

            // DİKKAT: Burası background thread'dir.
            // UI veya @Published değişikliği yapacak bir fonksiyona gitmeden önce
            // Main Thread'e geçmelisin.

            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }

                // 1. Durumu kontrol et
                switch settings.authorizationStatus {
                case .notDetermined:
                    if let onNotDetermined {
                        onNotDetermined()
                    } else {
                        // Hiç sorulmamış -> İzin İste
                        self.askForPermission() // askForPermission içinde de async var, sorun yok.
                    }

                case .authorized, .provisional, .ephemeral:
                    // Zaten izin verilmiş -> Direkt Backend'e kaydet
                    UIApplication.shared.registerForRemoteNotifications()
                    self.registerCurrentDevice()  // ARTIK GÜVENLİ (Main thread içindeyiz)

                case .denied:
                    break

                @unknown default:
                    break
                }
            }
        }
    }

    private func askForPermission() {
        #if DEBUG || SK_ISITMA_OLCUM
        // Blok 356 ölçüm yuvası: ısıtma penceresinde push izni sayımı (Release'te yok).
        SKIsitmaSayaci.ortak.say(.pushIzni)
        #endif
        UNUserNotificationCenter.current().requestAuthorization(options: [
            .alert, .badge, .sound,
        ]) { granted, error in
            
            // Burası da background thread'dir. Main'e geçiyoruz:
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                
                if granted {
                    UIApplication.shared.registerForRemoteNotifications()
                    
                    // İzin verildikten hemen sonra backend kaydını başlat
                    self.registerCurrentDevice() // ARTIK GÜVENLİ
                } else {
                    // Permission denied
                }
            }
        }
    }

    func registerCurrentDevice() {
        // Artık burası Main Thread'de çağrıldığı için hata vermez.
        guard !isRegistering else { return }

        isRegistering = true // Hata buradaydı, şimdi düzeldi.
        errorMessage = nil

        // Y-08 (2026-08-12) — PUSH, OYUNCUNUN SEÇTİĞİ DİLDE GELİR.
        //
        // Burası `Locale.current.identifier` gönderiyordu: yani CİHAZIN dili.
        // Uygulama içinden Türkçe seçen ama telefonu İngilizce olan oyuncu
        // arayüzü Türkçe okuyup bildirimleri İngilizce alıyordu. Bu, bugün
        // `AppLocale` ile kapatılan `NSLocalizedString` tuzağının PUSH
        // hattındaki ikizidir: çeviri var, teslim yanlış adrese gidiyor.
        //
        // Sunucu şablon varyantları `tr-TR` / `en-US` olarak tohumlanmış
        // (`notification-template.seed.ts`) ve eşleşme BİREBİR yapılıyor
        // (`template.service.ts:207-210`) → gönderilen kod o kümeye
        // normalize edilir. Bilinmeyen dilde cihazın kendi kimliği korunur
        // (sunucu tarafı prefix eşlemesi onu yakalar).
        let locale = AppLocale.pushLocale()
        let timezone = TimeZone.current.identifier
        let appVersion =
            Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
            ?? "1.0"

        let authService = FirebaseAuthService.shared
        let sonYazilan = Self.sonYazilanKayit // X314: ana kuyrukta okunur

        Publishers.Zip(
            authService.getTokenAsync(),
            authService.getDeviceToken()
        )
        // Combine akışında delay ve retry eklemiştik (önceki konuşmadan), burası aynen kalabilir.
        // Eğer o kodu sildiysen tekrar eklemeni öneririm.
        .flatMap { bearerToken, fcmToken -> AnyPublisher<(NotificationsDevicesResponse, String?), Error> in
            // X314: yazılan kaydın anahtarı (hesap · token · dil). Bu süreçte aynısı zaten
            // yazıldıysa ikinci istek atılmaz (token gelişi ile kök görünüşü aynı açılışta yarışır).
            let anahtar = CihazKaydiKapisi.anahtar(uid: authService.currentUser?.uid, fcmToken: fcmToken, dil: locale)
            guard CihazKaydiKapisi.istekGerekli(anahtar: anahtar, sonYazilan: sonYazilan) else {
                return Empty().eraseToAnyPublisher()
            }
            return NotificationsDevicesService.shared.createDeviceToken(
                bearerToken: bearerToken,
                fcmToken: fcmToken,
                locale: locale,
                timezone: timezone,
                appVersion: appVersion
            )
            .map { ($0, anahtar) }
            .eraseToAnyPublisher()
        }
        .receive(on: DispatchQueue.main) // Sonuç zaten main thread'e düşüyor, burası doğru.
        .sink { [weak self] completion in
            guard let self else { return }
            self.isRegistering = false
            if case .failure(let error) = completion {
                self.errorMessage = error.localizedDescription
            }
        } receiveValue: { [weak self] (response, yazilanAnahtar) in
            Self.sonYazilanKayit = yazilanAnahtar
            self?.registeredDevice = response.data
            // 🔴 KALICI SAKLA (2026-08-21): eskiden kimlik yalnız BU VM'in
            // belleğindeydi ve uygulama kapanınca kayboluyordu. Çıkışta cihaz
            // token'ını iptal edebilmek için kimliğin oturumdan uzun yaşaması
            // gerekir — yoksa "revoke et" diyecek bir adres kalmaz.
            UserDefaults.standard.set(response.data.id, forKey: Self.kayitliCihazIdKey)
        }
        .store(in: &cancellables)
    }

    // MARK: - Çıkışta iptal

    /// Son kaydedilen cihaz kimliği (oturumlar arası yaşar).
    static let kayitliCihazIdKey = "chw.device.registeredId"

    /**
     Çıkışta cihaz token'ını sunucuda iptal eder — EN İYİ ÇABA.

     🔴 NEDEN GEREKLİ (2026-08-21): `SessionManager.signOut()` ne yerel
     hatırlatıcıları iptal ediyor ne sunucu token'ını düşürüyordu. Çıkmış
     oyuncunun cihazı push almaya devam ediyordu; prod'da 12 cihaz kayıtlı ve
     push fiilen gidiyor.

     ⚠ NEDEN "EN İYİ ÇABA" VE ÇIKIŞI BEKLETMEZ: `Authorization` başlığı geçerli
     bir Firebase token'ı ister, o da `Auth.signOut()`tan SONRA alınamaz. Bu
     yüzden istek çıkıştan ÖNCE ateşlenir ve sonucu beklenmez. Yarış olursa
     revoke başarısız olabilir — ve bu KABUL EDİLEBİLİR, çünkü savunma tek
     katmanlı değil:
       · yerel hatırlatıcılar zaten iptal edildi (asıl kazanç, ağ gerektirmez),
       · aynı cihazda YENİ giriş olduğunda sunucu sahipliği devralıp eski
         token'ı devre dışı bırakıyor (`createOrRefreshDeviceToken`).
     Kapanan senaryo şudur: **çıkış yapılır ve kimse girmez.**
     */
    static func cikistaCihazIptalEtBestEffort() {
        let defaults = UserDefaults.standard
        guard let deviceId = defaults.string(forKey: kayitliCihazIdKey), !deviceId.isEmpty else {
            return
        }
        // Kimliği HEMEN düş: istek başarısız olsa bile bu cihaz artık bu
        // hesabın kaydı sayılmaz; sonraki giriş yeniden kaydeder.
        defaults.removeObject(forKey: kayitliCihazIdKey)
        sonYazilanKayit = nil // X314: çıkıştan sonraki girişte token gelişi yeniden kaydedebilsin

        var abone: AnyCancellable?
        abone = FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<EmptyResponseBody, Error> in
                NotificationsDevicesService.shared
                    .revokeDeviceToken(bearerToken: token, deviceId: deviceId)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .sink(
                receiveCompletion: { _ in abone?.cancel(); abone = nil },
                receiveValue: { _ in }
            )
    }
}
