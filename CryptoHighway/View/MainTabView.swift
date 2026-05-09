//
//  MainTabView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import Combine
import SwiftUI

enum BottomTab: Equatable, Hashable {
    case activity
    case lfa     // Main-Navigator merkez tab — oyunun kalbi (LFAPlayView)
    case main    // Terminal — en sağda
    case pro
    case streak
}

enum PageContext: String, CaseIterable, Equatable {
    case terminal
    case signal
    case cryptoMarket
    case lfa
    case rift
    case fall

    var icon: String { "swapButton" }
    var iconActive: String { "swapButtonActive" }
    var title: String { self.rawValue.capitalized }
}

struct MainTabView: View {
    @EnvironmentObject private var router: MainFlowRouter

    @EnvironmentObject var userVM: UserViewModel
    // Not: lfaStore observation'ı LFAOnegetsuOverlayHost ve LFAOmegatsuResultHost leaf'lerine
    // taşındı. MainTabView artık her LFA tap'inde re-render olmuyor (30 APS × kayıp).
    @EnvironmentObject var notificationsVM: NotificationsDevicesViewModel
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel

    @State private var showSidebar = false
    @State private var showToast: Bool = false
    @State private var toastTitle: String = ""
    @State private var toastMessage: String = ""
    @State private var toastIcon: String = "info.circle.fill"
    @State private var toastColor: Color = .brand

    // Barbell feedback
    @State private var showBarbellFeedback: Bool = false
    @State private var barbellFeedbackText: String = ""
    @State private var barbellFeedbackIcon: String = ""
    @State private var barbellFeedbackColor: Color = .brand

    @AppStorage("userThemePreference") private var themePreference: String = "dark"
    // Plan §29.2 — show the Early Supporter welcome toast once per device.
    @AppStorage("earlySupporterToastShown") private var earlySupporterToastShown: Bool = false
    @State private var earlySupporterCancellable: AnyCancellable? = nil
    // Plan §29.4 — Streak tab "!" badge when today's chain is still pending.
    // Source: LFAOmegatsuResultHost writes lfaLastChainTs after every chain.
    // No signalVM observer needed (perf-safe: @AppStorage updates are rare).
    @AppStorage("lfaLastChainTs") private var lastChainTs: Double = 0
    @AppStorage("lfaLastChainStreak") private var lastChainStreak: Int = 0

    /// `true` when the user has an active streak but hasn't completed
    /// today's Omegatsu yet — show "!" badge on the Streak tab.
    private var streakAtRisk: Bool {
        guard lastChainStreak > 0, lastChainTs > 0 else { return false }
        let last = Date(timeIntervalSince1970: lastChainTs)
        return !Calendar.current.isDateInToday(last)
    }
    var selectedColorScheme: ColorScheme? {
        switch themePreference {
        case "dark": return .dark
        case "light": return .light
        default: return nil
        }
    }

    var tabBarStaticHeight: CGFloat { normalizeHeight(65) }

    /// Default LFA tab — Main-Navigator merkez "oyunun kalbi".
    /// 2026-05-02 — Activity tab eklendi (sol-en-sol). Default landing
    /// Terminal (.main) — kullanıcı "oyunun merkezi terminal" dedi.
    @State private var selectedTab: BottomTab = .main
    @State private var lastTabTapTime: Date = .distantPast
    @State private var lastTappedTab: BottomTab? = nil

    // Maximinimalist double-tap pulse counter — tab altı hairline sweep
    // tetikleyici. tabBinding setter'da double-tap detect edilince ilgili
    // counter arttırılır; NewCustomTabBar TabBarItem onChange ile sweep
    // animasyonunu çalar.
    @State private var lfaDoubleTapPulse: Int = 0
    @State private var terminalDoubleTapPulse: Int = 0
    @State private var proDoubleTapPulse: Int = 0

    // CryptoMarket (Pro) tab visibility flag.
    /// Plan §60 PASS 5 (2026-04-27) — Pro tab AKTİVASYON. User direktifi:
    /// "aktiflestir". LongShortSheet `createOrder` request body'si
    /// ATTACK/REINFORCE'a backward-compat çevrildi (legacy + yeni backend
    /// her ikisi de accept eder); Market.swift close button'ları zaten
    /// ATTACK/REINFORCE; SideFormatter UI display'ini Long/Short'a unify
    /// eder backend response form bağımsız. Backend §57 PASS 1 deploy
    /// state'i bilinmiyor — deploy edildiyse z.preprocess çalışır, edilmediyse
    /// legacy z.nativeEnum yine ATTACK/REINFORCE accept ediyor → her iki
    /// durumda Pro tab functional. Pozisyon açma/kapama path'leri canlı.
    private let showProTab = true
    /// Plan §44 (2026-04-27) — LFA dedicated tap tab kaldırıldı. Streak hub
    /// "LFA" label'ıyla tek anchor; LFAPlayView'a Side-Navigator + StreakHub
    /// "Play to continue streak" CTA + LFACore Activity tap üzerinden push
    /// erişim korunur. Tab bar 2 tab gözükür: [LFA (eski Streak) | Terminal].
    /// Pro post-launch v1.1 açılınca 3. tab olarak sağa girer.
    private let showLfaTab = false
    /// 2026-05-02 — Önceden Activity sol-en-sol tab'dı; user direktifi
    /// (yeni): "EN SOLDA LFA gelecek; LFA'dayken LFA'ya tıklayınca Activity
    /// ekranı açılacak." Activity tab'ı bar'dan kalkar, LFA (showStreakTab)
    /// sol-en-sol kalır, double-tap → pushActivity. Activity hala
    /// Side-Navigator destination ve LFA double-tap üzerinden erişilebilir.
    private let showActivityTab = false

    // Streak tab: günde en az 1 LFA Chain Complete = 1 streak.
    private let showStreakTab = true

    /// 2026-05-03 — Main-Navigator dinamik tint, aktif tab + ilgili state'e
    /// göre renk alır (TabView .tint() animated geçer):
    ///   • Pro tab + coin → BTC orange / ETH blue / SOL purple
    ///   • Terminal tab + mode → BUY yeşil / SELL kırmızı (TerminalActionPanel
    ///     button rengiyle bire bir; tab + button tek görsel sinyal)
    ///   • Diğer tab'larda → brand cyan
    private var currentTabTint: Color {
        switch router.activeTab {
        case .pro:
            switch router.proSelectedCoin {
            case "BTC": return Color(hex: "F7931A")  // Bitcoin orange
            case "ETH": return Color(hex: "627EEA")  // Ethereum lavender blue
            case "SOL": return Color(hex: "9945FF")  // Solana purple
            default:    return .brandTunes400
            }
        case .main:
            return router.terminalIsBuyMode
                ? Color(hex: "10B981")    // Buy green
                : Color(hex: "EF4444")    // Sell red
        default:
            return .brandTunes400
        }
    }

    private var tabBinding: Binding<BottomTab> {
        Binding(
            get: { selectedTab },
            set: { newTab in
                let now = Date()
                let isDoubleTap = (newTab == lastTappedTab) && (now.timeIntervalSince(lastTabTapTime) < 0.4)
                lastTabTapTime = now
                lastTappedTab = newTab

                // Maximinimalist FeedbackLevel — Apple HIG uyumlu, native
                // TabView içinde gerçekleşen tek dopamine kanalı:
                //   .acknowledge (single tap) → selectionChange haptic, SFX yok
                //   .medium (double tap)      → medium haptic + .combo SFX
                // Tactile + auditory farklılık çift tık'ı bilinçli aksiyon
                // olarak ayırt eder; visual değişim native bar'da yapılamaz.
                if isDoubleTap {
                    SFXManager.shared.play(.combo, haptic: .medium)
                    // Custom bar hairline sweep tetikleyici per-tab counter
                    switch newTab {
                    case .streak: lfaDoubleTapPulse += 1
                    case .main:   terminalDoubleTapPulse += 1
                    case .pro:    proDoubleTapPulse += 1
                    default:      break
                    }
                } else {
                    SFXManager.shared.haptic(.selectionChange)
                }

                let isAtRoot: Bool = {
                    switch newTab {
                    case .activity: return router.activityPath.isEmpty
                    case .lfa: return router.lfaPath.isEmpty
                    case .main: return router.mainPath.isEmpty
                    case .pro: return router.proPath.isEmpty
                    case .streak: return router.streakPath.isEmpty
                    }
                }()

                if newTab == selectedTab {
                    if isDoubleTap || isAtRoot {
                        // Double-tap or already at root+top → go to depth screen
                        navigateToDepthScreen(for: newTab)
                    } else {
                        // Same tab, scroll to top + refresh
                        router.popToRoot()
                    }
                } else {
                    selectedTab = newTab
                    router.activeTab = newTab
                    router.selectedBottomTab = newTab
                    router.popToRoot()
                }
            }
        )
    }

    /// Same-tab tap actions
    private func navigateToDepthScreen(for tab: BottomTab) {
        switch tab {
        case .activity:
            showSidebar = true
        case .lfa:
            // LFA tab zaten oyun — double-tap LFACore Settings (item equip + badges) açar.
            router.pushLFACoreSettings()
        case .main:
            // Plan §62 (2026-05-02) — Terminal'deyken tekrar tap → BUY/SELL
            // toggle. Her tap'te sürekli toggle. NewTerminalView observer
            // bu counter'ı izler ve `vm.isBuyMode.toggle()` çağırır.
            router.terminalToggleTradeModeCounter += 1
        case .pro:
            // Plan §66 (2026-05-02) — Pro'dayken tekrar tap → selectedCoin
            // cycle (BTC → ETH → SOL → BTC). CryptoView observer counter'ı
            // izler; her artış bir sonraki coin'e geçer + chart yeniden
            // fetch olur. Eski popToRoot() davranışı kaldırıldı (zaten
            // root'tan başka yere push yok).
            // 2026-05-04 — User: "ayni islevini korurken uzerine bir de
            // eger sayfanin yukarisinda degilse sayfayi yukari alsin".
            // Cycle korunur, ek olarak scroll-to-top fire edilir.
            router.proScrollToTopCounter += 1
            router.proCoinCycleCounter += 1
        case .streak:
            // 2026-05-02 (yeni direktif) — "LFA'dayken LFA'ya tıklayınca
            // Activity ekranı açılacak." LFA tab artık sol-en-sol; tek-tap
            // LFAPlayView (gameplay), tab içindeyken tekrar tap → Activity
            // (oyuncunun "bana ait" hub sayfası). StreakHub erişimi
            // Side-Navigator > "LFA Hub" üzerinden korunur.
            router.pushActivity()
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Main-Navigator 3 tab order: LFA (left) → Terminal (center) → Pro (right).
            // 2026-05-10: Native TabView'in tab bar'ı `.toolbar(.hidden, for:
            // .tabBar)` ile gizlendi. NewCustomTabBar (Maximinimalist) bu
            // ZStack'in bottom'unda overlay olarak yerleşir — A+B+badge
            // visual dopamine native bar'da yapılamadığı için custom çözüm.
            // SideMenuView z-order olarak en üstte kalır (fullscreen overlay).
            TabView(selection: tabBinding) {
                // MARK: - ACTIVITY (LEFT-MOST) — Plan §61 (2026-05-02) user
                // direktifi: "Main-Navigator'un soluna basınca Activity
                // sayfası açılacak." Oyuncunun "bana ait" hub sayfası
                // (P1X balance + LFAEquipment + LFABadge + uPNL).
                // Side-Navigator destination olarak da erişilebilir kalır
                // (MainFlowRouter `.activity` case korunur — backward-compat).
                if showActivityTab {
                    NavigationStack(path: $router.activityPath) {
                        ActivityView()
                            .withRouterDestinations(router: router)
                            .enableFullSwipeBack()
                    }
                    .toolbar(.hidden, for: .tabBar)
                    .tabItem {
                        // CryptoHighway logosu (Assets.xcassets/Icons/Logo).
                        // tabAssetImage asset'i 20pt'a sığdırır, SF Symbol değil.
                        Image(uiImage: Self.tabAssetImage("Logo"))
                        Text("Activity")
                    }
                    .tag(BottomTab.activity)
                }

                // MARK: - LFA — Plan §64 (2026-05-02) user direktifi:
                // "Main-Navigator deki LFA ya basınca LFA sayfası açılsın."
                // LFA = oyun (Laser Focus Again). Tab tap → LFAPlayView.
                // LFAGame (Equipment) Sidebar > Try-Train > "LFA Equipment"
                // link'inden erişilir. StreakHubView (Hub) Sidebar > "LFA Hub".
                if showStreakTab {
                    NavigationStack(path: $router.streakPath) {
                        LFAPlayView()
                            .withRouterDestinations(router: router)
                            .enableFullSwipeBack()
                    }
                    .toolbar(.hidden, for: .tabBar)
                    .tabItem {
                        Image(uiImage: Self.tabSymbolImage("scope"))
                        Text("LFA")
                    }
                    .badge(streakAtRisk ? "!" : nil)
                    .tag(BottomTab.streak)
                }

                // MARK: - LFA dedicated tap tab — Plan §44'te tab bar'dan
                // kaldırıldı. LFAPlayView destination router'da kalır,
                // Side-Navigator + StreakHub Play CTA ile push edilir.
                // showLfaTab = false default; flag bırakıldı çünkü post-launch
                // re-enable kolay olsun.
                if showLfaTab {
                    NavigationStack(path: $router.lfaPath) {
                        LFAPlayView()
                            .withRouterDestinations(router: router)
                            .enableFullSwipeBack()
                    }
                    .toolbar(.hidden, for: .tabBar)
                    .tabItem {
                        Image(uiImage: Self.tabSymbolImage("scope"))
                        Text("LFA Play")
                    }
                    .tag(BottomTab.lfa)
                }

                // MARK: - TERMINAL (CENTER) — marketplace, purchase, intel
                NavigationStack(path: $router.mainPath) {
                    NewTerminalView()
                        .withRouterDestinations(router: router)
                        .enableFullSwipeBack()
                }
                .toolbar(.hidden, for: .tabBar)
                .tabItem {
                    Image(uiImage: Self.tabSymbolImage("arrow.up.arrow.down"))
                    Text("Terminal")
                }
                .tag(BottomTab.main)

                // MARK: - PRO (RIGHT) — CryptoMarket sandbox sim. User direktifi
                // (2026-04-27): "Pro tab'ı Main-Navigator'un sağına koy".
                // Plan §57 PASS 2 ROLLBACK: showProTab=false → backend deploy
                // edilince true flip. Tab order: [LFA | Terminal | Pro].
                if showProTab {
                    NavigationStack(path: $router.proPath) {
                        CryptoView()
                            .withRouterDestinations(router: router)
                            .enableFullSwipeBack()
                    }
                    .toolbar(.hidden, for: .tabBar)
                    .tabItem {
                        Image(uiImage: Self.tabSymbolImage("chart.line.uptrend.xyaxis"))
                        Text("Pro")
                    }
                    .tag(BottomTab.pro)
                }
            }
            .tint(currentTabTint)
            .environment(\.openSidebar, { showSidebar = true })
            .gesture(
                DragGesture(minimumDistance: 50, coordinateSpace: .global)
                    .onEnded { value in
                        let horizontal = value.translation.width
                        guard abs(horizontal) > abs(value.translation.height) else { return }

                        // Visible tab ordering (left → right):
                        //   .activity (if visible) → .streak (if visible) → .lfa (if visible) → .main (Terminal) → .pro (if visible, RIGHT)
                        let order: [BottomTab] = {
                            var arr: [BottomTab] = []
                            if showActivityTab { arr.append(.activity) }
                            if showStreakTab { arr.append(.streak) }
                            if showLfaTab { arr.append(.lfa) }
                            arr.append(.main)
                            if showProTab { arr.append(.pro) }
                            return arr
                        }()
                        guard let currentIndex = order.firstIndex(of: selectedTab) else { return }

                        if horizontal < -50 {
                            // Swipe left → next tab (or sidebar at end)
                            if currentIndex + 1 < order.count {
                                let nextTab = order[currentIndex + 1]
                                selectedTab = nextTab
                                router.activeTab = nextTab
                                router.selectedBottomTab = nextTab
                            } else {
                                router.pushProfile(context: .terminal)
                            }
                        } else if horizontal > 50 {
                            // Swipe right → previous tab (sidebar before activity)
                            if currentIndex - 1 >= 0 {
                                let prevTab = order[currentIndex - 1]
                                selectedTab = prevTab
                                router.activeTab = prevTab
                                router.selectedBottomTab = prevTab
                            } else {
                                showSidebar = true
                            }
                        }
                        hapticFeedback()
                    }
            )

            // MARK: - Maximinimalist Main-Navigator Bar
            // Native TabView bar gizlendi; bu custom bar A+B+badge visual
            // dopamine'i taşır. Per-tab dynamic accent (Pro coin / Terminal
            // mode / brand cyan), streakAtRisk badge, double-tap hairline
            // sweep, Pro coin sub-label.
            NewCustomTabBar(
                selectedTab: $selectedTab,
                accentColor: currentTabTint,
                lfaBadge: streakAtRisk ? "!" : nil,
                proCoinLabel: selectedTab == .pro ? router.proSelectedCoin : "",
                showStreakTab: showStreakTab,
                showProTab: showProTab,
                onTap: { tab in
                    // tabBinding setter mevcut tüm logic'i yürütür: haptic,
                    // double-tap detection, navigateToDepthScreen, pulse
                    // counters. Custom bar burada sadece signal sağlar.
                    tabBinding.wrappedValue = tab
                },
                lfaDoubleTapPulse: lfaDoubleTapPulse,
                terminalDoubleTapPulse: terminalDoubleTapPulse,
                proDoubleTapPulse: proDoubleTapPulse
            )

            // MARK: - Side Menu
            SideMenuView(isShowing: $showSidebar)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        // Main-Navigator oyunun her yerinde aktif — TabBarHiddenKey artık ignore edilir.
        // .preference(key: TabBarHiddenKey.self, value: true) çağırıları no-op olur,
        // depth screen'lerde de tab bar kalır.
        // LFA overlay'leri — lfaStore observation scoped host'lara taşındı.
        // MainTabView tap başına re-render olmaz; host'lar yalnız ilgili @Published değiştiğinde tetiklenir.
        .overlay(alignment: .center) {
            GlobalLoadingOverlayHost()
        }
        .overlay(alignment: .top) {
            // Ultimate basıldığında consumed_combo lock'lanır → dedicated banner.
            DropMultiplierLockedOverlayHost()
        }
        .overlay(alignment: .center) {
            LFAOnegetsuOverlayHost()
        }
        .overlay(alignment: .center) {
            LFAOmegatsuResultHost()
        }
        .overlay(alignment: .center) {
            // Achievement unlock celebration — sci-fi badge + SFX + haptic.
            // Fires on first-crossing of any milestone.
            AchievementCelebrationHost()
        }
        .overlay(alignment: .center) {
            PnLCelebrationHost()
        }
        // Plan §42 PASS 1 ayrı overlay yanlış spec'ti — Try Again katmanı
        // mevcut Chain Complete pop-up'ının İÇİNE entegre edildi
        // (LFAOmegatsuResultHost.omegatsuResultOverlay), ek host gerek yok.
        // Invisible leaf watching userVM + signalVM for milestone crossings.
        // Triggers detect+fire via AchievementsViewModel.
        .background(AchievementWatcher())
        // Invisible leaf watching wallet/items balance changes —
        // fires floating "+X P1X" / "+X GOLD" toast on increases.
        .background(BalanceDeltaWatcher())
        .overlay(alignment: .top) {
            if showToast {
                ToastMessageView(title: toastTitle, message: toastMessage, icon: toastIcon, accentColor: toastColor)
                    // Top'tan ince offset slide + opacity — Apple notification banner hissi
                    .transition(
                        .move(edge: .top)
                            .combined(with: .opacity)
                    )
                    .onAppear {
                        // Compact toast = daha kısa süre (3.0s yerine 3.0s, eski 4.0s'den kısa)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                            withAnimation(.easeInOut(duration: 0.25)) { showToast = false }
                        }
                    }
                    .onTapGesture {
                        SFXManager.shared.haptic(.light)
                        withAnimation(.easeInOut(duration: 0.2)) { showToast = false }
                    }
            }
        }
        .onReceive(
            NotificationCenter.default.publisher(for: .showInAppToast)
        ) { notification in
            if let userInfo = notification.userInfo,
               let title = userInfo["title"] as? String,
               let message = userInfo["message"] as? String
            {
                self.toastTitle = title
                self.toastMessage = message
                self.toastIcon = (userInfo["icon"] as? String) ?? "info.circle"
                if let colorHex = userInfo["color"] as? String {
                    self.toastColor = Color(hex: colorHex)
                } else {
                    self.toastColor = .brand
                }
                // Subtle SFX + selection haptic — bayağı değil
                SFXManager.shared.play(.combo, haptic: .selectionChange)
                withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) { self.showToast = true }
                userVM.getUnreadNotificationCount()
            }
        }
        .onReceive(
            NotificationCenter.default.publisher(for: .barbellToggled)
        ) { notification in
            if let activated = notification.userInfo?["activated"] as? Bool {
                hapticFeedback()
                barbellFeedbackText = activated
                    ? "Barbell Activated"
                    : "Barbell Deactivated\nAll Positions Closed"
                barbellFeedbackIcon = activated
                    ? "bolt.shield.fill"
                    : "xmark.shield.fill"
                barbellFeedbackColor = activated
                    ? Color(hex: "2DD4A8")
                    : .colorError
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    showBarbellFeedback = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        showBarbellFeedback = false
                    }
                }
            }
        }
        .onAppear {
            configureTabBarAppearance()
            notificationsVM.requestPermissionAndRegister()
            checkEarlySupporterWelcome()
            // 2026-05-02 — PriceTickService driver: launch'ta açık tab Pro mu
            // hemen bildir; sonraki tab değişimleri .onChange handler'da.
            PriceTickService.shared.setProTabVisible(router.activeTab == .pro)
        }
        .onChange(of: router.activeTab) { _, newTab in
            // Saliesine fiyat polling — Pro tab visible iken çalışır,
            // diğer tab'larda kapalı (battery saving).
            PriceTickService.shared.setProTabVisible(newTab == .pro)
        }
        .overlay {
            if showBarbellFeedback {
                VStack(spacing: normalizeHeight(6)) {
                    Image(systemName: barbellFeedbackIcon)
                        .font(.system(size: normalize(28), weight: .semibold))
                        .foregroundStyle(barbellFeedbackColor)
                    Text(barbellFeedbackText)
                        .font(.inter(normalize(13), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, normalizeWidth(24))
                .padding(.vertical, normalizeHeight(16))
                .background(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .fill(Color.colorTabBar.opacity(0.95))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(16))
                                .stroke(barbellFeedbackColor.opacity(0.3), lineWidth: 1)
                        )
                        .shadow(color: barbellFeedbackColor.opacity(0.2), radius: 12)
                )
                .transition(.scale.combined(with: .opacity))
            }
        }
        .overlay {
            if disclaimerVM.showFirstLaunchModal {
                DisclaimerModal()
                    .transition(.opacity)
            }
        }
        .background(Color.colorSurfaceDark3.ignoresSafeArea())
        .preferredColorScheme(selectedColorScheme)
        .onChange(of: router.selectedBottomTab) { _, newTab in
            if selectedTab != newTab {
                selectedTab = newTab
            }
        }
    }

    // MARK: - TabView Variants

    // MARK: - Tab Bar Appearance

    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = UIColor(Color.colorTabBar)
        appearance.shadowColor = UIColor.white.withAlphaComponent(0.2)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().unselectedItemTintColor = UIColor(Color.colorTextDark)
    }

    /// SF Symbol'ü belirtilen punto boyutunda UIImage olarak üretir.
    /// tabItem içinde frame/resizable çalışmadığı için UIImage seviyesinde boyut belirliyoruz.
    private static func tabSymbolImage(_ name: String, pointSize: CGFloat = 20) -> UIImage {
        let config = UIImage.SymbolConfiguration(pointSize: pointSize, weight: .regular, scale: .medium)
        return UIImage(systemName: name, withConfiguration: config) ?? UIImage()
    }

    /// Asset catalog'daki görseli belirtilen boyuta (pt) sığdırır.
    private static func tabAssetImage(_ name: String, size: CGFloat = 20) -> UIImage {
        guard let original = UIImage(named: name) else { return UIImage() }
        let target = CGSize(width: size, height: size)
        return UIGraphicsImageRenderer(size: target).image { _ in
            original.draw(in: CGRect(origin: .zero, size: target))
        }
    }

    /// Plan §29.2 — Early Supporter welcome toast. Fires once per device
    /// when a user first lands in the main app and the backend confirms
    /// an early-adopter (originalTransactionId == nil) Basic subscription.
    /// Idempotent across app launches via @AppStorage flag.
    private func checkEarlySupporterWelcome() {
        guard !earlySupporterToastShown else { return }

        earlySupporterCancellable = FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SubscriptionStatusService.shared
                    .getActiveSubscription(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { response in
                    guard let sub = response.data,
                          sub.isActive,
                          sub.isEarlyAdopterGrant
                    else { return }

                    earlySupporterToastShown = true
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: [
                            "title": "Welcome — Early Supporter",
                            "message": "Basic subscription is yours. Open the Streak tab to begin.",
                            "icon": "sparkles",
                            "color": "2DD4A8",
                        ]
                    )
                }
            )
    }

}

// MARK: - Helper Extension
extension View {
    fileprivate func withRouterDestinations(router: MainFlowRouter) -> some View {
        self.navigationDestination(for: MainFlowRouter.Screen.self) { screen in
            router.destinationView(for: screen)
        }
    }
}

// MARK: - TabBar Hidden Preference Key
struct TabBarHiddenKey: PreferenceKey {
    static var defaultValue: Bool = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

// MARK: - PageContext Environment Key
private struct PageContextKey: EnvironmentKey {
    static let defaultValue: PageContext = .terminal
}

extension EnvironmentValues {
    var pageContext: PageContext {
        get { self[PageContextKey.self] }
        set { self[PageContextKey.self] = newValue }
    }
}

extension View {
    func pageContext(_ context: PageContext) -> some View {
        environment(\.pageContext, context)
    }
}

// MARK: - Sidebar Environment Key
struct OpenSidebarKey: EnvironmentKey {
    static let defaultValue: () -> Void = {}
}

extension EnvironmentValues {
    var openSidebar: () -> Void {
        get { self[OpenSidebarKey.self] }
        set { self[OpenSidebarKey.self] = newValue }
    }
}

