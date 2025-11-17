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
    func pop() { if !path.isEmpty { path.removeLast() } }
    func popToRoot() { path = .init() }
    
    
    @ViewBuilder
    func destinationView(for screen: Screen) -> some View {
        switch screen {
        case .profile(let source):
            Profile(source: source)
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
        case .friends:
            Friends()
                .navigationBarBackButtonHidden()
        case .settings:
            Settings()
                .navigationBarBackButtonHidden()
        case .leaderBoard(let source):
            LeaderBoard(source: source)
                .navigationBarBackButtonHidden()
        case .connectSolanaWallet:
            ConnectSolanaWallet()
                .navigationBarBackButtonHidden()
        case let .maintenance(title, description):
            if let title, let description {
                MaintenanceView(title: title, description: description)
                    .navigationBarBackButtonHidden()
            } else {
                MaintenanceView()
                    .navigationBarBackButtonHidden()
            }
        }
    }
}
