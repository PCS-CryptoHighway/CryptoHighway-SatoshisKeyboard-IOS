import Foundation
import SwiftUI

@MainActor
final class MainFlowRouter: ObservableObject {
    // MARK: - Properties
    @Published var path: [Screen] = []

    // MARK: - Destinations
    enum Screen: Hashable {
        case profile(context: PageContext)
        case accountInfo
        case wallet
        case trade
        case inventory
        case friends
        case settings
        case leaderBoard(context: PageContext)
        case connectSolanaWallet
        case maintenance(title: String?, description: String?)
        case notifications
        case signal
        case oldTerminal
        case history
        case historyDetail(params: HistoryDetailParams)
        case pnlAnalysis
        case notificationsSettings
        case chooseLanguage
        case updatePassword
        case privacyPolicy
        case termsOfUse
    }

    // MARK: - Navigation Actions
    func pushProfile(context: PageContext) {
        if path.last == .profile(context: context) {
            return
        }
        path.append(.profile(context: context))
    }

    func pushAccountInfo() {
        path.append(.accountInfo)
    }

    func pushTrade() {
        path.append(.trade)
    }

    func pushWallet() {
        if path.last == .wallet {
            return
        }
        path.append(.wallet)
    }

    func pushInventory() {
        if path.last == .inventory {
            return
        }
        path.append(.inventory)
    }

    func pushFriends() {
        path.append(.friends)
    }

    func pushSettings() {
        path.append(.settings)
    }

    func pushLeaderBoard(context: PageContext) {
        path.append(.leaderBoard(context: context))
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
    
    func pushOldTerminal() {
        path.append(.oldTerminal)
    }
    
    func pushHistoryView() {
        path.append(.history)
    }
    
    func pushHistoryDetailView(params: HistoryDetailParams){
        path.append(.historyDetail(params: params))
    }
    
    func pushPnlAnalysisView() {
        path.append(.pnlAnalysis)
    }
    
    func pushNotificationsSettings(){
        path.append(.notificationsSettings)
    }
    
    func pushChooseLanguage(){
        path.append(.chooseLanguage)
    }
    
    func pushUpdatePassword(){
        path.append(.updatePassword)
    }
    
    func pushPrivacyPolicy(){
        path.append(.privacyPolicy)
    }
    
    func pushTermsOfUse(){
        path.append(.termsOfUse)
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
            case .profile(let context): Profile(context: context)
            case .accountInfo: AccountInfo()
            case .wallet: Wallet()
            case .trade: Trade()
            case .inventory: Inventory()
            case .friends: Friends()
            case .settings: Settings()
            case .leaderBoard(let context): LeaderBoard(context: context)
            case .connectSolanaWallet: ConnectSolanaWallet()
            case .maintenance(let title, let description):
                if let title, let description {
                    MaintenanceView(title: title, description: description)
                } else {
                    MaintenanceView()
                }
            case .notifications: Notifications()
            case .signal: Signal()
            case .oldTerminal: Terminal()
            case .history: HistoryView()
            case .historyDetail(let params): HistoryDetailView(params: params)
            case .pnlAnalysis: PnlAnalysisView()
            case .notificationsSettings: NotificationsSettingsView()
            case .chooseLanguage: ChooseLanguageView()
            case .updatePassword: UpdatePasswordView()
            case .privacyPolicy: PrivacyPolicySheet()
            case .termsOfUse: TermsOfUseSheet()
            }
        }
        .navigationBarBackButtonHidden()
        .interactiveDismissDisabled(false)
    }
}
