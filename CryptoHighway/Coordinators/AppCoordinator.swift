import UIKit
import SwiftUI
import Combine

final class AppCoordinator: Coordinator {
    let navigationController: UINavigationController
    private var window: UIWindow?
    private var authCoordinator: AuthCoordinator?
    private var mainCoordinator: MainCoordinator?
    private var cancellables: Set<AnyCancellable> = []
    private let session = SessionManager.shared
    
    init(window: UIWindow?) {
        self.window = window
        self.navigationController = UINavigationController()
        self.navigationController.navigationBar.isHidden = true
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
        // AuthCoordinator'ı başlat ve root'u animasyonla değiştir
        let authCoordinator = AuthCoordinator(navigationController: navigationController)
        self.authCoordinator = authCoordinator
        authCoordinator.onAuthSucceeded = { [weak self] in
            self?.startMainFlow()
        }
        authCoordinator.start()
        
        guard let window = window else { return }
        UIView.transition(with: window,
                          duration: 0.35,
                          options: .transitionCrossDissolve,
                          animations: {
            window.rootViewController = self.navigationController
        }, completion: nil)
    }
    
    private func startMainFlow() {
        let mainCoordinator = MainCoordinator(navigationController: navigationController)
        self.mainCoordinator = mainCoordinator
        mainCoordinator.onLogoutRequested = { [weak self] in
            self?.startAuthFlow()
        }
        mainCoordinator.start()

        guard let window = window else { return }
        UIView.transition(with: window,
                          duration: 0.35,
                          options: .transitionCrossDissolve,
                          animations: {
            window.rootViewController = self.navigationController
        }, completion: nil)
    }
    
//    private func routeBySession() {
//        if session.isAuthenticated {
//            startMainFlow()
//        } else {
//            startAuthFlow()
//        }
//    }
//    
//    private func observeSessionChanges() {
//        session.$isAuthenticated
//            .removeDuplicates()
//            .receive(on: DispatchQueue.main)
//            .sink { [weak self] isAuth in
//                guard let self = self else { return }
//                if isAuth {
//                    self.startMainFlow()
//                } else {
//                    self.startAuthFlow()
//                }
//            }
//            .store(in: &cancellables)
//    }
}
