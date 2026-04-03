import Foundation
import SwiftUI

@MainActor
final class MainFlowRouter: ObservableObject {
    // MARK: - Properties
    @Published var activityPath: [Screen] = []
    @Published var mainPath: [Screen] = []
    @Published var proPath: [Screen] = []
    @Published var activeTab: BottomTab = .main
    @Published var selectedBottomTab: BottomTab = .main
    @Published var terminalDeeplink: TerminalTab? = nil
    @Published var selectedTerminalTab: TerminalTab = .crypto

    private var activePath: [Screen] {
        get {
            switch activeTab {
            case .activity: return activityPath
            case .main: return mainPath
            case .pro: return proPath
            }
        }
        set {
            switch activeTab {
            case .activity: activityPath = newValue
            case .main: mainPath = newValue
            case .pro: proPath = newValue
            }
        }
    }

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
        case lfa
        case oldTerminal
        case history
        case historyDetail(params: HistoryDetailParams)
        case pnlAnalysis
        case notificationsSettings
        case chooseLanguage
        case updatePassword
        case privacyPolicy
        case termsOfUse
        case terminalCaravan
        case adminPanel
        case lfaPlay
        case coinDetail(symbol: String, pairId: String? = nil, itemId: String? = nil)
    }

    // MARK: - Navigation Actions
    func pushProfile(context: PageContext) {
        if activePath.last == .profile(context: context) {
            return
        }
        activePath.append(.profile(context: context))
    }

    func pushAccountInfo() {
        activePath.append(.accountInfo)
    }

    func pushTrade() {
        activePath.append(.trade)
    }

    func pushWallet() {
        if activePath.last == .wallet {
            return
        }
        activePath.append(.wallet)
    }

    func pushInventory() {
        if activePath.last == .inventory {
            return
        }
        activePath.append(.inventory)
    }

    func pushFriends() {
        activePath.append(.friends)
    }

    func pushSettings() {
        activePath.append(.settings)
    }

    func pushLeaderBoard(context: PageContext) {
        activePath.append(.leaderBoard(context: context))
    }

    func pushConnectSolanaWallet() {
        activePath.append(.connectSolanaWallet)
    }

    func pushMaintenance(title: String? = nil, description: String? = nil) {
        activePath.append(.maintenance(title: title, description: description))
    }

    func pushNotificationsScreen() {
        activePath.append(.notifications)
    }

    func pushSignal() {
        activePath.append(.signal)
    }

    func pushLFA() {
        activePath.append(.lfa)
    }

    func pushLFAPlay() {
        activePath.append(.lfaPlay)
    }

    func pushOldTerminal() {
        activePath.append(.oldTerminal)
    }

    func pushHistoryView() {
        activePath.append(.history)
    }

    func pushHistoryDetailView(params: HistoryDetailParams){
        activePath.append(.historyDetail(params: params))
    }

    func pushPnlAnalysisView() {
        activePath.append(.pnlAnalysis)
    }

    func pushNotificationsSettings(){
        activePath.append(.notificationsSettings)
    }

    func pushChooseLanguage(){
        activePath.append(.chooseLanguage)
    }

    func pushUpdatePassword(){
        activePath.append(.updatePassword)
    }

    func pushPrivacyPolicy(){
        activePath.append(.privacyPolicy)
    }

    func pushTermsOfUse(){
        activePath.append(.termsOfUse)
    }
    
    func pushTerminalCaravan(){
        activePath.append(.terminalCaravan)
    }

    func pushAdminPanel() {
        activePath.append(.adminPanel)
    }

    func pushCoinDetail(symbol: String, pairId: String? = nil, itemId: String? = nil) {
        activePath.append(.coinDetail(symbol: symbol, pairId: pairId, itemId: itemId))
    }

    func pop() {
        if !activePath.isEmpty {
            activePath.removeLast()
        }
    }

    func popToRoot() {
        activePath.removeAll()
    }

    func navigateToTerminal(_ tab: TerminalTab) {
        mainPath.removeAll()
        DispatchQueue.main.async {
            self.selectedBottomTab = .main
            self.activeTab = .main
            self.terminalDeeplink = tab
        }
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
            case .signal: Signal(onOpenMarket: { self.navigateToTerminal(.crypto) })
            case .lfa: LFAModeSelectionView()
            case .lfaPlay: LFAPlayView()
            case .oldTerminal: Terminal()
            case .history: HistoryView()
            case .historyDetail(let params): HistoryDetailView(params: params)
            case .pnlAnalysis: PnlAnalysisView()
            case .notificationsSettings: NotificationsSettingsView()
            case .chooseLanguage: ChooseLanguageView()
            case .updatePassword: UpdatePasswordView()
            case .privacyPolicy: PrivacyPolicySheet()
            case .termsOfUse: TermsOfUseSheet()
            case .terminalCaravan: TerminalCaravanView()
            case .adminPanel: AdminPanelView()
            case .coinDetail(let symbol, let pairId, let itemId): CoinDetailView(symbol: symbol, pairId: pairId, itemId: itemId)
            }
        }
        .navigationBarBackButtonHidden()
        .interactiveDismissDisabled(false)
    }
}
