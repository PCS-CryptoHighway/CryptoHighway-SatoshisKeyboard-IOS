//
//  AppDelegate.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import AVFoundation
import FirebaseAuth
import FirebaseCore
import FirebaseMessaging
import UIKit
import SwiftUI
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate,
    UNUserNotificationCenterDelegate, MessagingDelegate
{

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication
            .LaunchOptionsKey: Any]?
    ) -> Bool {
        // HUNİNİN GİRİŞİ — her şeyden ÖNCE (2026-08-06). Bugüne dek ölçtüğümüz
        // `app_open` MainTabView.onAppear'daydı, yani auth'tan SONRA: "kaç kişi
        // uygulamayı açtı" sorusu yapısal olarak cevapsızdı, ölçtüğümüz şey
        // "kaç kişi oyuna ULAŞTI"ydı. Burası hunini paydası.
        //
        // Aynı çağrı bir önceki oturumun temiz kapanıp kapanmadığını da bildirir
        // (çöküş görünürlüğü, üçüncü taraf SDK olmadan).
        //
        // SENKRON AĞ YOK: yalnız birkaç UserDefaults okuması; kuyruğa yazım ve
        // gönderim .utility kuyruğuna devredilir → 400 ms soğuk açılış bütçesi
        // korunur. FirebaseApp.configure()'dan ÖNCE çağrılır ki o zincirde
        // olabilecek bir çöküş bile bir sonraki açılışta görünsün.
        // ÖLÇÜM ALTYAPISI (2026-08-17, DEBUG-only) — anlatım perdelerinin
        // "görüldü" tohumu. Buraya konuyor çünkü perdelerin kararı sonradan
        // OKUNUYOR (`DisclaimerViewModel.checkFirstLaunch`, carousel host,
        // coachmark motoru); tohum onlardan ÖNCE yazılmazsa kare yine perde
        // gösterir. Release'de gövdesi BOŞ, davranış değişmez.
        // Gerekçe ve sözleşme: `Utils/ProbeDefaultsSeed.swift`.
        ProbeDefaultsSeed.applyIfRequested()
        // Kaydırma/dokunma jestleri (`-probeScroll` / `-probeTap`, DEBUG):
        // kanıt kaydırmanın altındaysa ya da bir dokunuşun arkasındaysa
        // parmağın yerine geçer. Sözleşme: `Utils/ProbeGestures.swift`.
        ProbeGestures.scheduleIfRequested()

        // 🔴 GÖRSEL BELLEK TAVANI — ÖLÇÜMDEN DOĞDU (2026-09-12).
        //    Prod örnekleri: bellek 114 MB'ı geçince takılma 3,4 KATINA çıkıyor
        //    (12,0 → 50,1 ms/s · r = 0,492) ve bellek geri İNMİYOR — Terminal
        //    p50 75 MB iken sonraki her ekranın MİNİMUMU 95-134 MB.
        //    Sebep: resim önbelleğine hiç sınır konmamıştı; yapılandırma
        //    yokken Kingfisher varsayılanı cihaz belleğinin %25'idir.
        //    Gerekçenin tamamı: `Components/Common/GorselBellekKapisi.swift`.
        //    ⚠ AĞ YOK, DİSK YOK — yalnız birkaç alan ataması; açılış bütçesi
        //      bozulmaz ve bu yüzden telemetriden ÖNCE çağrılabilir.
        GorselBellekKapisi.kur()

        // YEREL SUNUCU KEŞFİ (2026-09-28, sk-bonjour) — ağ işi kendi kuyruğunda,
        // ana iş parçacığını bekletmez. Yalnız `SKBonjourKesfi = YES` derlemede
        // (Debug + TestFlight) tarayıcı kurar; App Store derlemesinde no-op.
        // Telemetriden ÖNCE: ilk gönderim bulunan adrese gidebilsin.
        SKSunucuKesfi.shared.baslat()

        FunnelTelemetry.shared.beginSession()
        FunnelTelemetry.shared.installCrashHandlers()
        // 2026-08-16 — `unclean_shutdown` gerçek kurulumlarda %70'ti ve NEDENİ
        // görünmüyordu (`uncaught_exception` sıfır → ObjC istisnası değil).
        // MetricKit Apple'ın KENDİ tanısıdır: sinyal / OOM / watchdog ayrımını
        // getirir. Üçüncü-parti SDK eklenmedi (gizlilik taahhüdü korunur).
        // Yalnız abonelik kurulur — ağ yok, disk yok, açılış bütçesi bozulmaz.
        if #available(iOS 14.0, *) {
            CrashDiagnostics.shared.start()
        }

        // 🔴 PUAN İSTEMİ GÖZLEMCİLERİ — TEK SATIR, AMA OLMAYINCA DOSYA ÖLÜ
        //    (2026-09-17 · hüküm 21.290). `ReviewPrompt` yazılmıştı, beş kapısı
        //    ve kendi bağlantıları hazırdı, ama `begin()` hiçbir yerden
        //    çağrılmıyordu: 12 kazanım sayacı hiç dolmuyor, istem hiç
        //    sorulmuyordu. Dosyanın kendi uyarısı birebir gerçekleşmiş.
        //    Ölçüldü: dinlediği İKİ bildirim de gerçekten post ediliyor
        //    (`.positionClosed` beş yerden `PnLClosePayload` ile,
        //     `.achievementCelebrationEnded` tören bitiminde) — yani gözlemci
        //    dolu kapıda bekliyordu, eksik olan yalnız kurulumdu.
        //    BURADA: ölçüm/altyapı kümesinin sonunda. Ağ yok, disk yok, yalnız
        //    iki NotificationCenter aboneliği — açılış bütçesine dokunmaz.
        //    Idempotent (ikinci çağrı no-op), bu yüzden yeniden kurulumda da
        //    güvenli. NÖBET: tools/numbers/puan_istemi_kurulumu_guard.py
        ReviewPrompt.begin()

        UIRefreshControl.appearance().tintColor = .white
        // Override point for customization after application launch.
        FirebaseApp.configure()
        configureAudioSession()
        // 20.27 — giriş duvarının 16 MiB arka planı ARKA PLANDA çözülür; oyuncu
        // duvara vardığında (onboarding 60+ sn) hazırdır. Ana thread'e dokunmaz.
        EsikGorseli.isit()
        handleFirstLaunchSignOut()

        UNUserNotificationCenter.current().delegate = self
        Messaging.messaging().delegate = self

        application.registerForRemoteNotifications()

        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )
    }

    func application(
        _ application: UIApplication,
        didDiscardSceneSessions sceneSessions: Set<UISceneSession>
    ) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }

    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        Messaging.messaging().apnsToken = deviceToken
    }

    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        // Failed to register for remote notifications
    }

    func messaging(
        _ messaging: Messaging,
        didReceiveRegistrationToken fcmToken: String?
    ) {
        // X314: kök göründüğünde APNs token henüz yoksa kayıt düşüyordu (FCM token vermez) ve
        // bu kanca boş olduğu için o oturumda cihaz hiç kaydolmuyordu. Token gelince kayıt bir
        // kez yeniden denenir; kapı (oturum · izin · aynı kayıt) `CihazKaydiKapisi`nde.
        guard let fcmToken, !fcmToken.isEmpty else { return }
        DispatchQueue.main.async {
            NotificationsDevicesViewModel.shared?.fcmTokenGeldi(fcmToken)
        }
    }

    // Uygulama AÇIKKEN bildirim gelince burası çalışır
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler:
            @escaping (UNNotificationPresentationOptions) -> Void
    ) {

        let content = notification.request.content

        // N-06 (2026-08-11): iki yedek metin SABİT TÜRKÇE gömülüydü — İngilizce
        // cihazdaki oyuncu, dil ayarından bağımsız Türkçe bir toast görüyordu.
        let safeTitle = content.title.isEmpty
            ? AppLocale.t("notif.fallback.title")
            : content.title
        let safeBody = content.body.isEmpty
            ? AppLocale.t("notif.fallback.body")
            : content.body

        // UI Güncellemesi yapılacağı için Main Thread'e alıyoruz
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: .showInAppToast,
                object: nil,
                userInfo: [
                    "title": safeTitle,
                    "message": safeBody,
                    "icon": "bell.fill",
                    // C-17 — hardcode değil token hex'i (Color.tierPremiumHex).
                    "color": Color.tierPremiumHex,
                    // C-16 — bildirimin adlandırdığı varış toast'a TAŞINIR:
                    // dokunuş bildirime dokunmakla AYNI yere gider (32 sunucu
                    // şablonunun deepLink'i; yoksa boş = tap sadece kapatır).
                    "deepLink": (content.userInfo["deepLink"] as? String) ?? "",
                ]
            )
        }
        completionHandler([])
    }

    // Bildirime DOKUNULUNCA (app arka planda/kapalı) — deep-link route.
    // Yalnız yerel Daily Return reset reminder'ı işlenir (userInfo deeplink);
    // FCM/uzak bildirimler eskisi gibi varsayılan davranışta kalır (no-op).
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        if userInfo["deeplink"] as? String == "daily_return" {
            // Sahne auto-present akışını aç. Cold-start'ta home henüz yüklü
            // olmayabilir; requestPresentation kaynağı saklayıp fetch tetikler
            // ve yüklenince available guard'ıyla tek-atış açar.
            Task { @MainActor in
                DailyReturnViewModel.shared.requestPresentation(source: "notif")
            }
        } else if userInfo["deeplink"] as? String == "lfa_play" {
            // C-18 — streak hatırlatması LFA'ya iner ("/lfa" rotası .streak
            // sekmesine gider; N-05 kararıyla aynı sözlük).
            Task { @MainActor in
                PushDeepLinkRouter.shared.handle("/lfa")
            }
        } else if let deepLink = userInfo["deepLink"] as? String {
            // HÜKÜM SÜPÜRMESİ (2026-08-09): FCM/uzak bildirimlerin deepLink'i
            // artık işlenir — bildirim metninin adlandırdığı varışa gidilir
            // (PushDeepLinkHost route sözlüğü; bilinmeyen yol no-op).
            Task { @MainActor in
                PushDeepLinkRouter.shared.handle(deepLink)
            }
        }
        completionHandler()
    }
}

extension Notification.Name {
    static let showInAppToast = Notification.Name("showInAppToast")
    /// Misafir köprüsü (2026-08-15): ACCOUNT_LINK_REQUIRED yakalayan yüzey
    /// bunu post eder; MainTabView LinkAccountSheet'i açar (T0-8 dersi:
    /// yalnız-mesajlı hata bir çıkmazdır — her kapı İLERLETEN aksiyon taşır).
    static let presentAccountLink = Notification.Name("presentAccountLink")
    /// B1 — BAĞ ZİNCİRİ (2026-08-18): drop popup'ının köprü satırı bunu
    /// post eder, `MainTabView` envantere route eder. Router host'a enjekte
    /// EDİLMEZ — kökte yeni reaktif kaynak yasağı (AttributeGraph dersi);
    /// kanonik emsal `.achievementCTA`.
    static let dropOpenInventory = Notification.Name("dropOpenInventory")

    #if DEBUG
    /// `-uiProbe dropnow` — drop popup'ını GERÇEK yolundan sahneye koyar
    /// (Omegatsu sonucu beklemeden). Emsal: `postFounderRealizePop`.
    /// **Release'e derlenmez.** Kanıt karesi olmadan B1 "indi" sayılmaz.
    static let debugStageItemDrop = Notification.Name("debugStageItemDrop")

    /// `-uiProbe forgenow` — forge BAŞARI törenini sahneye koyar.
    /// Aynı gerekçe: tören yalnız gerçek bir dövme başarısında doğuyor,
    /// yani B3'ün kapısı simülatörde kanıtlanamazdı. **Release'e derlenmez.**
    static let debugStageForgeSuccess = Notification.Name("debugStageForgeSuccess")

    /// `-uiProbe forgegate` — B3 kapısının ROTA nöbeti.
    static let debugForgeEquipGate = Notification.Name("debugForgeEquipGate")

    /// `-uiProbe orderjoin` — B7: Orders'ın üye-olmayan dalını zorlar.
    static let debugForceOrderJoinState = Notification.Name("debugForceOrderJoinState")
    #endif
    static let gameActionPerformed = Notification.Name("gameActionPerformed")
    static let barbellToggled = Notification.Name("barbellToggled")
}

extension AppDelegate {
    /// Diğer uygulamaların / telefonun müziğini KESME. iOS default'u `.soloAmbient`
    /// kullanıcının arka-plan müziğini durduruyordu (splash AVPlayer + SFX session'ı
    /// aktive edince). `.ambient` + `.mixWithOthers` = oyun sesleri kullanıcının
    /// müziğiyle KARIŞIR, müzik devam eder; sessiz anahtarına da saygı duyar.
    fileprivate func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // non-fatal — ses oturumu yapılandırılamadıysa oyun yine çalışır.
        }
    }

    fileprivate func handleFirstLaunchSignOut() {
        let hasLaunchedKey = "hasLaunchedOnce"
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: hasLaunchedKey) == false {
            defaults.set(true, forKey: hasLaunchedKey)
            defaults.synchronize()
            do {
                try Auth.auth().signOut()
            } catch {
                // First-launch signOut failed
            }
        }
    }
    /// 🔴 OOM KANITININ SON HALKASI (2026-08-16). iOS, bir uygulamayı
    /// öldürmeden ÖNCE uyarır. Uyarı geliyor ve hemen ardından
    /// `unclean_shutdown` geliyorsa sebep TARTIŞMASIZ jetsam'dır; uyarı hiç
    /// gelmiyorsa OOM hipotezi ÇÜRÜR ve sebep başka yerdedir (Swift trap /
    /// watchdog). Bu olay MetricKit'ten farklı olarak KULLANICI İZNİNE BAĞLI
    /// DEĞİLDİR — bu yüzden ilk cevabı o değil bu verecek.
    func applicationDidReceiveMemoryWarning(_ application: UIApplication) {
        FunnelTelemetry.shared.emit(.memoryWarning)
        // 20.27 — 16 MiB'lık eşik bitmap'i bellek baskısında BIRAKILIR (jetsam'a
        // yem olmamak için); bir sonraki fırsatta arka planda yeniden ısıtılır.
        EsikGorseli.birak()
        EsikGorseli.isit()
        // 20.42 — aktif olmayan ambiyans player'ları da bırak (7 CAF, 413 KB-2,35 MB).
        AmbienceManager.shared.onbellegiBosalt()
    }

}
