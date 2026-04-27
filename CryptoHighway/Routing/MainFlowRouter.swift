import Foundation
import SwiftUI

@MainActor
final class MainFlowRouter: ObservableObject {
    // MARK: - Properties
    @Published var activityPath: [Screen] = []
    @Published var lfaPath: [Screen] = []
    @Published var mainPath: [Screen] = []
    @Published var proPath: [Screen] = []
    @Published var streakPath: [Screen] = []
    /// Plan §44 — Default Streak hub (label "LFA"). LFA dedicated tap tab
    /// kaldırıldı; LFAPlayView push destination olarak kalır (Side-Navigator
    /// + StreakHubView "Play to continue streak" CTA'dan).
    @Published var activeTab: BottomTab = .streak
    @Published var selectedBottomTab: BottomTab = .streak
    @Published var terminalDeeplink: TerminalTab? = nil
    @Published var selectedTerminalTab: TerminalTab = .store

    /// Plan §59 — Page title (sol-üst, Top-Navigator'un YUKARISINDA gösterilir).
    /// Her sayfa onAppear'da `router.pageTitle = "X"` set eder; navigation
    /// pop'unda yeni sayfa override eder. Boş ise TopNavigatorBar render etmez.
    @Published var pageTitle: String = "LFA"

    /// Navigation push anında siyah ekran + back-chevron race condition'ı kapatır.
    /// GlobalLoadingOverlayHost bu flag'i observe eder → ReaderLoadingView render eder.
    @Published var isLoadingDestination: Bool = false
    private var loadingDismissTask: Task<Void, Never>?

    private var activePath: [Screen] {
        get {
            switch activeTab {
            case .activity: return activityPath
            case .lfa: return lfaPath
            case .main: return mainPath
            case .pro: return proPath
            case .streak: return streakPath
            }
        }
        set {
            switch activeTab {
            case .activity: activityPath = newValue
            case .lfa: lfaPath = newValue
            case .main: mainPath = newValue
            case .pro: proPath = newValue
            case .streak: streakPath = newValue
            }
        }
    }

    // MARK: - Destinations
    enum Screen: Hashable {
        case profile(context: PageContext)
        case accountInfo
        case wallet
        case trade
        case activity   // Side-Navigator'dan push edilen Activity hub
        case inventory
        case friends
        case settings
        case leaderBoard(context: PageContext)
        case maintenance(title: String?, description: String?)
        case notifications
        case signal
        case lfa
        case history
        case historyDetail(params: HistoryDetailParams)
        case pnlAnalysis
        case notificationsSettings
        case chooseLanguage
        case updatePassword
        case privacyPolicy
        case termsOfUse
        case terminalCaravan
        case lfaPlay
        case quantumForge
        case coinDetail(symbol: String, pairId: String? = nil, itemId: String? = nil)
        case purchase(tab: PurchaseTab = .subscriptions)
        case lfaCoreSettings
        case lfaLaser   // Side-Navigator → Try-Train → passive income hub (memory glossary_lfa.md)
        case tutorials  // Side-Navigator → Help → centralized tutorial hub
        case dailyChallenge   // Side-Navigator → Daily → Plan §16.3 modifier rotator
        case achievements     // Side-Navigator + Profile → milestone wall (client-side computed)
        case subscriptionStatus
        case showcaseManagement
        case userStats
        case rewards
    }

    // MARK: - Navigation Loading Overlay
    /// Navigation push yapılacağında siyah ekran + back-chevron race window'unu
    /// kapatmak için ReaderLoadingView overlay'ini tetikler. Varsayılan 450ms
    /// sonra otomatik söner — bu süre push commit + first-render için yeterli.
    /// Async data bekleyen destination'lar `extendLoading(durationMs:)` ile uzatabilir.
    func triggerNavLoading(durationMs: Int = 450) {
        loadingDismissTask?.cancel()
        isLoadingDestination = true
        // Soft navigation SFX + light haptic — every push feels "alive"
        // (billionaire-app polish). Apple system tap sound is muted by
        // silent switch so it respects user preference.
        SFXManager.shared.play(.tap, haptic: .light)
        loadingDismissTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(durationMs) * 1_000_000)
            guard !Task.isCancelled else { return }
            isLoadingDestination = false
        }
    }

    /// Destination view'ın kendi async fetch'i için ek loading süresi ister.
    /// Örn. PurchaseScreen IAP ürünlerini yüklerken çağırır.
    func extendLoading(durationMs: Int = 600) {
        triggerNavLoading(durationMs: durationMs)
    }

    /// Destination view ready olduğunda overlay'i manuel kapatır (opsiyonel).
    func dismissNavLoading() {
        loadingDismissTask?.cancel()
        isLoadingDestination = false
    }

    // MARK: - Navigation Actions
    func pushProfile(context: PageContext) {
        if activePath.last == .profile(context: context) {
            return
        }
        triggerNavLoading()
        activePath.append(.profile(context: context))
    }

    func pushAccountInfo() {
        triggerNavLoading()
        activePath.append(.accountInfo)
    }

    func pushTrade() {
        triggerNavLoading()
        activePath.append(.trade)
    }

    func pushActivity() {
        if activePath.last == .activity { return }
        triggerNavLoading()
        activePath.append(.activity)
    }

    func pushWallet() {
        if activePath.last == .wallet {
            return
        }
        triggerNavLoading()
        activePath.append(.wallet)
    }

    func pushInventory() {
        if activePath.last == .inventory {
            return
        }
        triggerNavLoading()
        activePath.append(.inventory)
    }

    func pushFriends() {
        triggerNavLoading()
        activePath.append(.friends)
    }

    func pushSettings() {
        triggerNavLoading()
        activePath.append(.settings)
    }

    func pushLeaderBoard(context: PageContext) {
        triggerNavLoading()
        activePath.append(.leaderBoard(context: context))
    }

    func pushMaintenance(title: String? = nil, description: String? = nil) {
        triggerNavLoading()
        activePath.append(.maintenance(title: title, description: description))
    }

    func pushNotificationsScreen() {
        triggerNavLoading()
        activePath.append(.notifications)
    }

    func pushSignal() {
        triggerNavLoading()
        activePath.append(.signal)
    }

    func pushLFA() {
        triggerNavLoading()
        activePath.append(.lfa)
    }

    func pushLFAPlay() {
        triggerNavLoading()
        activePath.append(.lfaPlay)
    }

    func pushHistoryView() {
        triggerNavLoading()
        activePath.append(.history)
    }

    func pushHistoryDetailView(params: HistoryDetailParams){
        triggerNavLoading()
        activePath.append(.historyDetail(params: params))
    }

    func pushPnlAnalysisView() {
        triggerNavLoading()
        activePath.append(.pnlAnalysis)
    }

    func pushNotificationsSettings(){
        triggerNavLoading()
        activePath.append(.notificationsSettings)
    }

    func pushChooseLanguage(){
        triggerNavLoading()
        activePath.append(.chooseLanguage)
    }

    func pushUpdatePassword(){
        triggerNavLoading()
        activePath.append(.updatePassword)
    }

    func pushPrivacyPolicy(){
        triggerNavLoading()
        activePath.append(.privacyPolicy)
    }

    func pushTermsOfUse(){
        triggerNavLoading()
        activePath.append(.termsOfUse)
    }

    func pushTerminalCaravan(){
        triggerNavLoading()
        activePath.append(.terminalCaravan)
    }

    func pushQuantumForge() {
        triggerNavLoading()
        activePath.append(.quantumForge)
    }

    func pushPurchase(tab: PurchaseTab = .subscriptions) {
        triggerNavLoading()
        activePath.append(.purchase(tab: tab))
    }

    func pushLFACoreSettings() {
        triggerNavLoading()
        activePath.append(.lfaCoreSettings)
    }

    func pushLFALaser() {
        triggerNavLoading()
        activePath.append(.lfaLaser)
    }

    func pushTutorials() {
        triggerNavLoading()
        activePath.append(.tutorials)
    }

    func pushDailyChallenge() {
        triggerNavLoading()
        activePath.append(.dailyChallenge)
    }

    func pushAchievements() {
        triggerNavLoading()
        activePath.append(.achievements)
    }

    func pushSubscriptionStatus() {
        triggerNavLoading()
        activePath.append(.subscriptionStatus)
    }

    func pushShowcaseManagement() {
        triggerNavLoading()
        activePath.append(.showcaseManagement)
    }

    func pushUserStats() {
        triggerNavLoading()
        activePath.append(.userStats)
    }

    func pushRewards() {
        triggerNavLoading()
        activePath.append(.rewards)
    }

    func pushCoinDetail(symbol: String, pairId: String? = nil, itemId: String? = nil) {
        triggerNavLoading()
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
            case .activity: ActivityView()
            case .inventory: Inventory()
            case .friends: Friends()
            case .settings: Settings()
            case .leaderBoard(let context): LeaderBoard(context: context)
            case .maintenance(let title, let description):
                if let title, let description {
                    MaintenanceView(title: title, description: description)
                } else {
                    MaintenanceView()
                }
            case .notifications: Notifications()
            case .signal: Signal(onOpenMarket: {})
            case .lfa: LFAPlayView()
            case .lfaPlay: LFAPlayView()
            case .history: HistoryView()
            case .historyDetail(let params): HistoryDetailView(params: params)
            case .pnlAnalysis: PnlAnalysisView()
            case .notificationsSettings: NotificationsSettingsView()
            case .chooseLanguage: ChooseLanguageView()
            case .updatePassword: UpdatePasswordView()
            case .privacyPolicy: PrivacyPolicySheet()
            case .termsOfUse: TermsOfUseSheet()
            case .terminalCaravan: TerminalCaravanView()
            case .quantumForge: QuantumForgeView()
            case .coinDetail(let symbol, let pairId, let itemId): CoinDetailView(symbol: symbol, pairId: pairId, itemId: itemId)
            case .purchase(let tab): PurchaseScreen(selectedTab: tab)
            case .lfaCoreSettings: LFAGame()
            case .lfaLaser: LFALaserView()
            case .tutorials: TutorialHubView()
            case .dailyChallenge: DailyChallengeView()
            case .achievements: AchievementsView()
            case .subscriptionStatus: SubscriptionStatus()
            case .showcaseManagement: ShowcaseManagement()
            case .userStats: UserStats()
            case .rewards: RewardsView()
            }
        }
        .navigationBarBackButtonHidden()
        .interactiveDismissDisabled(false)
    }
}
