import Foundation
import SwiftUI

final class MainFlowRouter: ObservableObject {
    @Published var path = NavigationPath()
    typealias SuiteMode = MainTabView.SuiteMode
    enum Screen: Hashable {
        case profile(source: SuiteMode)
        case accountInfo
        case wallet
        case trade
        case inventory
        case friends
        case settings
        case leaderBoard(source: SuiteMode)
        case connectSolanaWallet
        case maintenance(title: String?, description: String?)
        case notifications
        case signal
    }
    func pushProfile(from source: SuiteMode) { path.append(Screen.profile(source: source)) }
    func pushAccountInfo() { path.append(Screen.accountInfo) }
    func pushTrade() { path.append(Screen.trade) }
    func pushWallet() { path.append(Screen.wallet) }
    func pushInventory() { path.append(Screen.inventory) }
    func pushFriends() { path.append(Screen.friends) }
    func pushSettings() { path.append(Screen.settings) }
    func pushLeaderBoard(from source: SuiteMode) {path.append(Screen.leaderBoard(source: source))}
    func pushConnectSolanaWallet() {path.append(Screen.connectSolanaWallet)}
    func pushMaintenance(title: String? = nil, description: String? = nil) { path.append(Screen.maintenance(title: title, description: description)) }
    func pushNotificationsScreen(){path.append(Screen.notifications)}
    func pushSignal(){path.append(Screen.signal)}
    func pop() { if !path.isEmpty { path.removeLast() } }
    func popToRoot() { path = .init() }
    
    
    @ViewBuilder
    func destinationView(for screen: Screen) -> some View {
        switch screen {
        case .profile(let source):
            Profile(source: source)
                .navigationBarBackButtonHidden()
                .interactiveDismissDisabled(false)
        case .accountInfo:
            AccountInfo()
                .navigationBarBackButtonHidden()
                .interactiveDismissDisabled(false)
        case .wallet:
            Wallet()
                .navigationBarBackButtonHidden()
                .interactiveDismissDisabled(false)
        case .trade:
            Trade()
                .navigationBarBackButtonHidden()
                .interactiveDismissDisabled(false)
        case .inventory:
            Inventory()
                .navigationBarBackButtonHidden()
                .interactiveDismissDisabled(false)
        case .friends:
            Friends()
                .navigationBarBackButtonHidden()
                .interactiveDismissDisabled(false)
        case .settings:
            Settings()
                .navigationBarBackButtonHidden()
                .interactiveDismissDisabled(false)
        case .leaderBoard(let source):
            LeaderBoard(source: source)
                .navigationBarBackButtonHidden()
                .interactiveDismissDisabled(false)
        case .connectSolanaWallet:
            ConnectSolanaWallet()
                .navigationBarBackButtonHidden()
                .interactiveDismissDisabled(false)
        case let .maintenance(title, description):
            if let title, let description {
                MaintenanceView(title: title, description: description)
                    .navigationBarBackButtonHidden()
                    .interactiveDismissDisabled(false)
            } else {
                MaintenanceView()
                    .navigationBarBackButtonHidden()
                    .interactiveDismissDisabled(false)
            }
        case .notifications:
            Notifications()
                .navigationBarBackButtonHidden()
                .interactiveDismissDisabled(false)
        case .signal:
            Signal()
                .navigationBarBackButtonHidden()
                .interactiveDismissDisabled(false)
        }
    }
}
