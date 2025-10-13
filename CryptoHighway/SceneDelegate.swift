import UIKit
import SwiftUI

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private var appCoordinator: AppCoordinator?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {

        guard let windowScene = (scene as? UIWindowScene) else { return }
        Normalize.configure(contentArea: .safe)

        let window = UIWindow(windowScene: windowScene)
        self.window = window
        let appCoordinator = AppCoordinator(window: window)
        self.appCoordinator = appCoordinator
        appCoordinator.start()
        
        // SceneDelegate.swift, willConnectTo içinde
        _ = WalletLinkFlow.shared
    }
    
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else {
            print("Gelen URL alınamadı.")
            return
        }
        
        // Gelen URL'i, işlemesi için PhantomLinkManager'a gönder.
        PhantomLinkManager.shared.handleCallback(url: url)
    }
}
