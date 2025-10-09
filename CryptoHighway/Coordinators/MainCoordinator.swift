import UIKit
import SwiftUI
import Combine

final class MainCoordinator: Coordinator {
    let navigationController: UINavigationController
    private let router = MainFlowRouter()
    private let session = SessionManager.shared
    
    var onLogoutRequested: (() -> Void)?

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    func start() {
//        router.onOpenProfile = { [weak self] in
//            self?.showProfile()
//        }
//        router.onOpenSettings = { [weak self] in
//            self?.showSettings()
//        }
//        router.onLogout = { [weak self] in
//            self?.handleLogout()
//        }
        
        // MainTabView SwiftUI -> UIHostingController
        let mainTabView = MainTabView().environmentObject(router)
        let hosting = UIHostingController(rootView: mainTabView)
        navigationController.setViewControllers([hosting], animated: false)
        navigationController.setNavigationBarHidden(true, animated: false)
    }
//
//    private func showProfile() {
//        let profile = Profile().environmentObject(router)
//        let hosting = UIHostingController(rootView: profile)
//        navigationController.pushViewController(hosting, animated: true)
//    }
//
//    private func showSettings() {
//        let settings = SettingsView().environmentObject(router) // örnek
//        let hosting = UIHostingController(rootView: settings)
//        navigationController.pushViewController(hosting, animated: true)
//    }

    private func handleLogout() {
        session.signOut()
        onLogoutRequested?()
    }
}
