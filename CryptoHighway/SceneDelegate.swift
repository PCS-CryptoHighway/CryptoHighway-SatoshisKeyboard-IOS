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

        startAppCoordinator(window: window)

        // SceneDelegate.swift, willConnectTo içinde
        _ = WalletLinkFlow.shared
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

    func scene(
        _ scene: UIScene,
        openURLContexts URLContexts: Set<UIOpenURLContext>
    ) {
        guard let url = URLContexts.first?.url else {
            print("Gelen URL alınamadı.")
            return
        }

        // Gelen URL'i, işlemesi için PhantomLinkManager'a gönder.
        PhantomLinkManager.shared.handleCallback(url: url)
    }
}
