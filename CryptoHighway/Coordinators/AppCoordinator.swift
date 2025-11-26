import Combine
import FirebaseAuth
import SwiftUI
import UIKit

final class AppCoordinator: Coordinator {
    private var window: UIWindow?
    private var cancellables: Set<AnyCancellable> = []
    private let session = SessionManager.shared

    private var isInInitialSignupFlow = false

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
                    self.isInInitialSignupFlow = false
                    self.startAuthFlow()
                case .signingUp:
                    if self.isInInitialSignupFlow {
                        break
                    }

                    self.startAuthFlowWithStoryPages()
                case .needsEmailVerify(let email):
                    // Email verification gerekiyor
                    self.isInInitialSignupFlow = false
                    self.startAuthFlowWithVerifyEmail(email: email)
                case .signedIn(_):
                    self.isInInitialSignupFlow = false
                    self.startMainFlow()
                }
            }
            .store(in: &cancellables)
    }

    private func startAuthFlowWithStoryPages() {
        let router = AuthFlowRouter()
        router.onSignedIn = { [weak self] in
            self?.startMainFlow()
        }

        // Firebase user'dan bilgileri al
        if let firebaseUser = Auth.auth().currentUser {
            router.createEmail = firebaseUser.email ?? ""
            router.createName = firebaseUser.displayName ?? ""
        }

        let rootView = RootView()
            .environmentObject(router)
        let hosting = UIHostingController(rootView: rootView)

        guard let window = window else { return }
        UIView.transition(
            with: window,
            duration: 0.35,
            options: .transitionCrossDissolve,
            animations: {
                window.rootViewController = hosting
            },
            completion: { _ in
                DispatchQueue.main.async {
                    router.pushStoryPages()
                }
            }
        )
    }

    private func startAuthFlowWithVerifyEmail(email: String) {
        let router = AuthFlowRouter()
        router.onSignedIn = { [weak self] in
            self?.startMainFlow()
        }

        // Email verification bilgilerini set et
        router.verifyEmail = email
        router.createEmail = email
        router.confirmType = "signup"

        // Firebase user'dan name'i al
        if let firebaseUser = Auth.auth().currentUser {
            router.createName = firebaseUser.displayName ?? ""
        }

        let rootView = RootView()
            .environmentObject(router)
        let hosting = UIHostingController(rootView: rootView)

        guard let window = window else { return }
        
        UIView.transition(
            with: window,
            duration: 0.35,
            options: .transitionCrossDissolve,
            animations: {
                window.rootViewController = hosting
            },
            completion: { _ in
                DispatchQueue.main.async {
                    router.pushVerifyEmail()
                }
            }
        )
    }

    private func startAuthFlow() {
        let router = AuthFlowRouter()
        router.onSignedIn = { [weak self] in
            self?.startMainFlow()
        }

        router.onSignupStarted = { [weak self] in
            self?.isInInitialSignupFlow = true
        }

        let rootView = RootView()
            .environmentObject(router)
        let hosting = UIHostingController(rootView: rootView)

        guard let window = window else { return }
        UIView.transition(
            with: window,
            duration: 0.35,
            options: .transitionCrossDissolve,
            animations: {
                window.rootViewController = hosting
            },
            completion: nil
        )
    }

    private func startMainFlow() {
        let router = MainFlowRouter()
        let mainTabView = MainTabView().environmentObject(router)
        let hosting = UIHostingController(rootView: mainTabView)

        // MainCoordinator'ı tamamen bypass ediyoruz
        // Çünkü SwiftUI NavigationStack kendi navigation'ını hallediyor
        guard let window = window else { return }
        UIView.transition(
            with: window,
            duration: 0.35,
            options: .transitionCrossDissolve,
            animations: {
                window.rootViewController = hosting  // Direkt hosting controller
            },
            completion: nil
        )
    }
}
