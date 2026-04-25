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
    @State private var selectedTab: BottomTab = .lfa
    @State private var lastTabTapTime: Date = .distantPast
    @State private var lastTappedTab: BottomTab? = nil

    // LFA-only launch: CryptoMarket (Pro) tab gizli. Post-launch re-enable için true yapılır.
    private let showProTab = false

    // Streak tab: günde en az 1 LFA Chain Complete = 1 streak.
    private let showStreakTab = true

    private var tabBinding: Binding<BottomTab> {
        Binding(
            get: { selectedTab },
            set: { newTab in
                hapticFeedback()
                let now = Date()
                let isDoubleTap = (newTab == lastTappedTab) && (now.timeIntervalSince(lastTabTapTime) < 0.4)
                lastTabTapTime = now
                lastTappedTab = newTab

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
            switch router.selectedTerminalTab {
            case .store: router.selectedTerminalTab = .item
            case .item: router.selectedTerminalTab = .signal
            case .signal: router.selectedTerminalTab = .store
            }
        case .pro:
            router.pushLFA()
        case .streak:
            // Streak hub'da double-tap doğrudan oyuna gönderir (LFA tab'a switch).
            selectedTab = .lfa
            router.activeTab = .lfa
            router.selectedBottomTab = .lfa
        }
    }

    var body: some View {
        ZStack {
            // Main-Navigator 3 tab order: Streak (left) → LFA (center) → Terminal (right).
            // Activity Side-Navigator'ın en üstünde (push destination); Pro post-launch açılır.
            // Tab bar oyunun her yerinde aktif kalır (`.toolbar(.visible, for: .tabBar)`).
            TabView(selection: tabBinding) {
                // MARK: - STREAK (LEFT) — günlük chain alışkanlık panosu
                if showStreakTab {
                    NavigationStack(path: $router.streakPath) {
                        StreakHubView()
                            .withRouterDestinations(router: router)
                            .enableFullSwipeBack()
                    }
                    .toolbar(.visible, for: .tabBar)
                    .tabItem {
                        Image(uiImage: Self.tabSymbolImage("link"))
                        Text("Streak")
                    }
                    .badge(streakAtRisk ? "!" : nil)
                    .tag(BottomTab.streak)
                }

                // MARK: - LFA (CENTER) — oyunun kalbi, dedicated tap sayfası
                NavigationStack(path: $router.lfaPath) {
                    LFAPlayView()
                        .withRouterDestinations(router: router)
                        .enableFullSwipeBack()
                }
                .toolbar(.visible, for: .tabBar)
                .tabItem {
                    Image(uiImage: Self.tabSymbolImage("scope"))
                    Text("LFA")
                }
                .tag(BottomTab.lfa)

                // MARK: - PRO (CryptoMarket) — LFA-only launch: gizli (showProTab=false)
                if showProTab {
                    NavigationStack(path: $router.proPath) {
                        CryptoView()
                            .withRouterDestinations(router: router)
                            .enableFullSwipeBack()
                    }
                    .toolbar(.visible, for: .tabBar)
                    .tabItem {
                        Image(uiImage: Self.tabSymbolImage("chart.line.uptrend.xyaxis"))
                        Text("Pro")
                    }
                    .tag(BottomTab.pro)
                }

                // MARK: - TERMINAL (RIGHT) — marketplace, purchase, intel
                NavigationStack(path: $router.mainPath) {
                    NewTerminalView()
                        .withRouterDestinations(router: router)
                        .enableFullSwipeBack()
                }
                .toolbar(.visible, for: .tabBar)
                .tabItem {
                    Image(uiImage: Self.tabSymbolImage("arrow.up.arrow.down"))
                    Text("Terminal")
                }
                .tag(BottomTab.main)
            }
            .tint(.brandTunes400)
            .environment(\.openSidebar, { showSidebar = true })
            .gesture(
                DragGesture(minimumDistance: 50, coordinateSpace: .global)
                    .onEnded { value in
                        let horizontal = value.translation.width
                        guard abs(horizontal) > abs(value.translation.height) else { return }

                        // Visible tab ordering (left → right):
                        //   .streak (if visible) → .lfa → .pro (if visible) → .main (Terminal)
                        let order: [BottomTab] = {
                            var arr: [BottomTab] = []
                            if showStreakTab { arr.append(.streak) }
                            arr.append(.lfa)
                            if showProTab { arr.append(.pro) }
                            arr.append(.main)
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

