import SwiftUI
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private var appCoordinator: AppCoordinator?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {

        guard let windowScene = (scene as? UIWindowScene) else { return }
        Normalize.configure(contentArea: .safe)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reloadApp),
            name: .languageChanged,
            object: nil
        )

        let window = UIWindow(windowScene: windowScene)
        self.window = window

#if DEBUG
        // A.1 KANIT KAPISI — `-uiProbe ev` KÖK seviyede yakalanır.
        // NEDEN BURADA: MainTabView'daki probe oturum açılmadan ateşlenmiyor
        // (taze simülatör giriş ekranında durur; diğer ölçüm turunda da aynı
        // duvara çarpıldı). EV bir EKRAN — görülmesi için oturum gerekmemeli.
        // Bu kapı EV'i taze ortam nesneleriyle mount eder: kullanıcı yok →
        // UNSWORN unvan, streak 0 → "DAY ONE", TME kapalı → şerit hiç çizilmez.
        // Yani A.1'in iki kanıt hâlinden TME'SİZ olanı doğrudan bu kapıdan çıkar.
        // Üretim yolu DEĞİŞMEZ: bayrak yoksa akış aynen AppCoordinator'a gider.
        let evProbeFlag: Bool = {
            let args = ProcessInfo.processInfo.arguments
            guard let ix = args.firstIndex(of: "-uiProbe"),
                  args.indices.contains(ix + 1) else { return false }
            return args[ix + 1] == "ev"
        }()

        // DERS (2026-08-29, ustadan): bu kapı bir süre CH Anatomi gövdesine
        // BUNDLE KİMLİĞİYLE bağlanmıştı — ikona dokununca oyun değil, tek başına
        // EV açılıyordu. Yanlıştı: EV'i gövdesiz göstermek "boşluğa açılan kapı"
        // kurar; oyun yok, gezinme yok, hiçbir oda çalışmaz. CH Anatomi canlı
        // oyunun TIPATIP AYNISI olmalı — tek farkı ANATOMİ (açılışta EV + tek tuş).
        // Bu bayrak yalnız ÖLÇÜM içindir (ekran görüntüsü/kanıt), gövde değil.
        if evProbeFlag {
            window.rootViewController = UIHostingController(
                rootView: EVView()
                    .environmentObject(MainFlowRouter())
                    .environmentObject(AuthViewModel())
                    .environmentObject(SignalViewModel())
                    .environmentObject(LFAStore())
                    // InstantComboView içindeki LFAButton'ın istedikleri —
                    // kartın kendi zinciri: card → LFAButton → (lfaVM, userVM).
                    .environmentObject(LFAViewModel())
                    .environmentObject(UserViewModel())
            )
            window.makeKeyAndVisible()
            return
        }
#endif
        startAppCoordinator(window: window)

        // 🔴 SOĞUK AÇILIŞ DEEP LINK (2026-08-22).
        // `cryptohighway://` şeması `Info.plist`te KAYITLIYDI ama hiçbir OS
        // giriş noktası onu işletmiyordu (`onOpenURL` 0 isabet): link uygulamayı
        // AÇIYOR ve hiçbir yere GİTMİYORDU — paylaşılan/tıklanan her link ölüydü.
        //
        // ⚠ Bu uygulama UIKit yaşam döngüsüdür (SwiftUI `App` DEĞİL), o yüzden
        // doğru kanca `.onOpenURL` değil `SceneDelegate`tir. VE İKİ AYRI KANCA
        // GEREKİR: uygulama KAPALIYKEN gelen link buradan (`connectionOptions`),
        // AÇIKKEN gelen link `scene(_:openURLContexts:)`ten düşer. Yalnız biri
        // bağlanırsa linklerin yarısı sessizce ölü kalır.
        //
        // Hedef, `PushDeepLinkRouter.pendingPath`e yazılıp `PushDeepLinkHost`
        // mount olunca tüketilir — o bekletme hattı ZATEN kurulu, yeniden
        // kurulmuyor (ikiz yol yasağı).
        for ctx in connectionOptions.urlContexts {
            _ = DeepLinkRouter.handle(ctx.url)
        }
    }

    /// SICAK AÇILIŞ — uygulama zaten ayaktayken gelen link.
    /// Soğuk açılış dalıyla AYNI yönlendiriciye gider; ikinci bir eşleme
    /// sözlüğü yazılmaz.
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        for ctx in URLContexts {
            _ = DeepLinkRouter.handle(ctx.url)
        }
    }

    private func startAppCoordinator(window: UIWindow) {
        let appCoordinator = AppCoordinator(window: window)
        self.appCoordinator = appCoordinator
        appCoordinator.start()
    }

    @objc private func reloadApp() {
        // Ana thread'de olduğumuzdan emin olalım
        DispatchQueue.main.async { [weak self] in
            guard let self = self, let window = self.window else { return }

            // AppCoordinator'ı yeniden başlatarak tüm ekranları sıfırla
            // Bu işlem, yeni dili (UserDefaults'tan alarak) yükleyecektir.
            self.startAppCoordinator(window: window)

            // İsteğe bağlı: Geçişin sert olmaması için ufak bir animasyon
            UIView.transition(
                with: window,
                duration: 0.3,
                options: .transitionCrossDissolve,
                animations: nil,
                completion: nil
            )
        }
    }

}
