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
        window.maximumContentSizeCategory = SKMetinSozlesmesi.enBuyukMetinBoyu   // Onay 294 · 1.a: metin boyu sınırı AX1
        self.window = window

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

            // X309 I1 (KARAR 166): tekil depolar dil değişiminden sağ çıkar; zil listesi
            // 10 dk önbellekli ve sunucu onu isteğin dilinde verir (`Accept-Language`).
            // Önbellek kökten ÖNCE düşer: yeni kök ilk okuyuşta yeni dille yeniden ister.
            // (Depo kuyrukları seri: `async` silme, sonraki `sync` okumadan önce koşar.)
            // X309 I2: `Service/Repository/` 14 depo tarandı; önbelleğinde sunucu-dilli metin
            // (uç `req.locale` ile giydiriyor) saklayan dördü düşer: User (eşyalar + zil) ·
            // Games (`/games`) · Signal (`/intel/current`) · StoreItems (`/store/items`).
            // Ötekilerin uçları dile bakmıyor (tablo: DURUM.md X309 I2).
            UserRepository.shared.invalidateAll()
            GamesRepository.shared.invalidate()
            SignalRepository.shared.invalidateAll()
            StoreItemsRepository.shared.invalidateAllItems()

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
