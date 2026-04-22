//
//  MainTabView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

enum BottomTab: Equatable, Hashable {
    case activity
    case main
    case pro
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

    @State private var isTabBarHidden = false

    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var lfaStore: LFAStore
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
    var selectedColorScheme: ColorScheme? {
        switch themePreference {
        case "dark": return .dark
        case "light": return .light
        default: return nil
        }
    }

    var tabBarStaticHeight: CGFloat { normalizeHeight(65) }

    @AppStorage("lfaScreenPosition") private var lfaPosition: ScreenPositionOption = .bottomCenter
    @AppStorage("lfaAppearanceMode") private var lfaAppearance: AppearanceOption = .signalOnly

    private var shouldShowLFAButton: Bool {
        if showSidebar { return false }
        switch lfaAppearance {
        case .hidden: return false
        case .signalOnly: return router.mainPath.last == .signal
        case .everywhere: return true
        }
    }

    @State private var selectedTab: BottomTab = .main
    @State private var lastTabTapTime: Date = .distantPast
    @State private var lastTappedTab: BottomTab? = nil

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
                    case .main: return router.mainPath.isEmpty
                    case .pro: return router.proPath.isEmpty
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
        case .main:
            switch router.selectedTerminalTab {
            case .store: router.selectedTerminalTab = .item
            case .item: router.selectedTerminalTab = .signal
            case .signal: router.selectedTerminalTab = .store
            }
        case .pro:
            router.pushLFA()
        }
    }

    var body: some View {
        ZStack {
            TabView(selection: tabBinding) {
                // MARK: - ACTIVITY
                NavigationStack(path: $router.activityPath) {
                    ActivityView()
                        .withRouterDestinations(router: router)
                        .enableFullSwipeBack()
                }
                .toolbar(isTabBarHidden ? .hidden : .visible, for: .tabBar)
                .animation(.default, value: isTabBarHidden)
                .tabItem {
                    Image(uiImage: Self.tabAssetImage("Logo"))
                    Text("Activity")
                }
                .tag(BottomTab.activity)

                // MARK: - MAIN (Terminal)
                NavigationStack(path: $router.mainPath) {
                    NewTerminalView()
                        .withRouterDestinations(router: router)
                        .enableFullSwipeBack()
                }
                .toolbar(isTabBarHidden ? .hidden : .visible, for: .tabBar)
                .animation(.default, value: isTabBarHidden)
                .tabItem {
                    Image(uiImage: Self.tabSymbolImage("arrow.up.arrow.down"))
                    Text("Terminal")
                }
                .tag(BottomTab.main)

                // MARK: - PRO (CryptoMarket)
                NavigationStack(path: $router.proPath) {
                    CryptoView()
                        .withRouterDestinations(router: router)
                        .enableFullSwipeBack()
                }
                .toolbar(isTabBarHidden ? .hidden : .visible, for: .tabBar)
                .animation(.default, value: isTabBarHidden)
                .tabItem {
                    Image(uiImage: Self.tabSymbolImage("chart.line.uptrend.xyaxis"))
                    Text("Pro")
                }
                .tag(BottomTab.pro)
            }
            .tint(.brandTunes400)
            .environment(\.openSidebar, { showSidebar = true })
            .gesture(
                DragGesture(minimumDistance: 50, coordinateSpace: .global)
                    .onEnded { value in
                        let horizontal = value.translation.width
                        guard abs(horizontal) > abs(value.translation.height) else { return }

                        if horizontal < -50 {
                            // Swipe left → next tab
                            switch selectedTab {
                            case .activity:
                                selectedTab = .main
                                router.activeTab = .main
                                router.selectedBottomTab = .main
                            case .main:
                                selectedTab = .pro
                                router.activeTab = .pro
                                router.selectedBottomTab = .pro
                            case .pro:
                                router.pushProfile(context: .cryptoMarket)
                            }
                        } else if horizontal > 50 {
                            // Swipe right → previous tab
                            switch selectedTab {
                            case .pro:
                                selectedTab = .main
                                router.activeTab = .main
                                router.selectedBottomTab = .main
                            case .main:
                                selectedTab = .activity
                                router.activeTab = .activity
                                router.selectedBottomTab = .activity
                            case .activity:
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
        .onPreferenceChange(TabBarHiddenKey.self) { shouldHide in
            self.isTabBarHidden = shouldHide
        }
        .overlay(alignment: .center) {
            if lfaStore.isOverlayVisible {
                OnegetsuOverlay(store: lfaStore)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .allowsHitTesting(true)
            }
        }
        .overlay(alignment: .top) {
            if showToast {
                ToastMessageView(title: toastTitle, message: toastMessage, icon: toastIcon, accentColor: toastColor)
                    .transition(.scale(scale: 0.9).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                            withAnimation { showToast = false }
                        }
                    }
                    .onTapGesture {
                        withAnimation { showToast = false }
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
                self.toastIcon = (userInfo["icon"] as? String) ?? "info.circle.fill"
                if let colorHex = userInfo["color"] as? String {
                    self.toastColor = Color(hex: colorHex)
                } else {
                    self.toastColor = .brand
                }
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { self.showToast = true }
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

