import UIKit
import SwiftUI
import Combine

final class AppCoordinator: Coordinator {
    private var window: UIWindow?
    private var cancellables: Set<AnyCancellable> = []
    private let session = SessionManager.shared
    
    init(window: UIWindow?) {
        self.window = window
    }
    
    func start() {
        SessionManager.shared.start()
        
        // Splash'ı root olarak göster ve ardından mevcut oturum durumuna göre yönlendir
        let splash = SplashVideoView { [weak self] in
            self?.observePhaseAndRoute()
        }
        let splashHost = UIHostingController(rootView: splash)
        window?.rootViewController = splashHost
        window?.makeKeyAndVisible()
    }
    
    private func observePhaseAndRoute() {
        SessionManager.shared.$phase
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] phase in
                guard let self = self else { return }
                switch phase {
                case .loading:
                    // splash'ta kal
                    break
                case .signedOut:
                    self.startAuthFlow()
                case .signingUp:
                    // Signup flow devam ediyor, mevcut akışı bozmayalım
                    break
                case .needsEmailVerify(_):
                    // Email verification gerekiyor ama önce kullanıcı sign in yapmalı
                    self.startAuthFlow()
                case .signedIn(_):
                    self.startMainFlow()
                }
            }
            .store(in: &cancellables)
    }
    
    private func startAuthFlow() {
        let router = AuthFlowRouter()
        router.onSignedIn = { [weak self] in
            self?.startMainFlow()
        }
        
        let rootView = RootView()
            .environmentObject(router)
        let hosting = UIHostingController(rootView: rootView)
        
        guard let window = window else { return }
        UIView.transition(with: window,
                          duration: 0.35,
                          options: .transitionCrossDissolve,
                          animations: {
            window.rootViewController = hosting
        }, completion: nil)
    }
    
    private func startMainFlow() {
        let router = MainFlowRouter()
        let mainTabView = MainTabView().environmentObject(router)
        let hosting = UIHostingController(rootView: mainTabView)
        
        // MainCoordinator'ı tamamen bypass ediyoruz
        // Çünkü SwiftUI NavigationStack kendi navigation'ını hallediyor
        guard let window = window else { return }
        UIView.transition(with: window,
                          duration: 0.35,
                          options: .transitionCrossDissolve,
                          animations: {
            window.rootViewController = hosting  // Direkt hosting controller
        }, completion: nil)
    }
}
