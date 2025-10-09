import Foundation
import SwiftUI
import UIKit

final class MainFlowRouter: ObservableObject {
    @Published var path = NavigationPath()
    enum Screen: Hashable {
        case profile
        case accountInfo
        case wallet
        case trade
        case inventory
        case settings
    }
    func pushProfile() { path.append(Screen.profile) }
    func pushAccountInfo() { path.append(Screen.accountInfo) }
    func pushTrade() { path.append(Screen.trade) }
    func pushWallet() { path.append(Screen.wallet) }
    func pushInventory() { path.append(Screen.inventory) }
    func pushSettings() { path.append(Screen.settings) }
    func pop() { if !path.isEmpty { path.removeLast() } }
    func popToRoot() { path = .init() }
    
    
    @ViewBuilder
    func destinationView(for screen: Screen) -> some View {
        switch screen {
        case .profile:
            Profile()
                .navigationBarBackButtonHidden()
        case .accountInfo:
            AccountInfo()
                .navigationBarBackButtonHidden()
        case .wallet:
            Wallet()
                .navigationBarBackButtonHidden()
        case .trade:
            Trade()
                .navigationBarBackButtonHidden()
        case .inventory:
            Inventory()
                .navigationBarBackButtonHidden()
        case .settings:
            Settings()
                .navigationBarBackButtonHidden()
        }
    }
}




extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }
    
    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return viewControllers.count > 1
    }
    
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        true
    }
}
