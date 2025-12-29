import Foundation
import SwiftUI

@MainActor
final class MainFlowRouter: ObservableObject {
    // MARK: - Properties
    @Published var path: [Screen] = []

    typealias SuiteMode = MainTabView.SuiteMode

    // MARK: - Destinations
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

    // MARK: - Navigation Actions
    func pushProfile(from source: SuiteMode) {
        path.append(.profile(source: source))
    }

    func pushAccountInfo() {
        path.append(.accountInfo)
    }

    func pushTrade() {
        path.append(.trade)
    }

    func pushWallet() {
        path.append(.wallet)
    }

    func pushInventory() {
        path.append(.inventory)
    }

    func pushFriends() {
        path.append(.friends)
    }

    func pushSettings() {
        path.append(.settings)
    }

    func pushLeaderBoard(from source: SuiteMode) {
        path.append(.leaderBoard(source: source))
    }

    func pushConnectSolanaWallet() {
        path.append(.connectSolanaWallet)
    }

    func pushMaintenance(title: String? = nil, description: String? = nil) {
        path.append(.maintenance(title: title, description: description))
    }

    func pushNotificationsScreen() {
        path.append(.notifications)
    }

    func pushSignal() {
        path.append(.signal)
    }

    func pop() {
        if !path.isEmpty {
            path.removeLast()
        }
    }

    func popToRoot() {
        path.removeAll()
    }

    // MARK: - View Builder
    @ViewBuilder
    func destinationView(for screen: Screen) -> some View {
        Group {
            switch screen {
            case .profile(let source): Profile(source: source)
            case .accountInfo: AccountInfo()
            case .wallet: Wallet()
            case .trade: Trade()
            case .inventory: Inventory()
            case .friends: Friends()
            case .settings: Settings()
            case .leaderBoard(let source): LeaderBoard(source: source)
            case .connectSolanaWallet: ConnectSolanaWallet()
            case .maintenance(let title, let description):
                if let title, let description {
                    MaintenanceView(title: title, description: description)
                } else {
                    MaintenanceView()
                }
            case .notifications: Notifications()
            case .signal: Signal()
            }
        }
        .navigationBarBackButtonHidden()
        .interactiveDismissDisabled(false)
    }
}
