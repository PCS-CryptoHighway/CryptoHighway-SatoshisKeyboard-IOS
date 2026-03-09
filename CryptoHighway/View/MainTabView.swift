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
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var friendsVM: FriendsViewModel
    @EnvironmentObject var walletVM: WalletViewModel
    @EnvironmentObject var binanceVM: BinanceViewModel
    @EnvironmentObject var orderVM: OrderViewModel
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var favoritesVM: FavoritesViewModel
    @EnvironmentObject var symbolSearchVM: SymbolSearchViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var caravanVM: CaravanViewModel
    @EnvironmentObject var caravanTopupsVM: CaravanTopupsViewModel
    @EnvironmentObject var leaderBoardVM: LeaderBoardViewModel
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var avatarVM: AvatarViewModel
    @EnvironmentObject var appInfoVM: AppInfoViewModel
    @EnvironmentObject var itemsVM: ItemsViewModel
    @EnvironmentObject var gamesVM: GamesViewModel
    @EnvironmentObject var notificationsVM: NotificationsDevicesViewModel
    @EnvironmentObject var notificationsPreferencesVM: NotificationsPreferencesViewModel
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @EnvironmentObject var pnlStatsVM: PnlStatsViewModel
    @EnvironmentObject var tradeVM: TradeViewModel

    @State private var showSidebar = false
    @State private var showToast: Bool = false
    @State private var toastTitle: String = ""
    @State private var toastMessage: String = ""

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
        case .signalOnly: return activePage == .signal && router.path.isEmpty
        case .everywhere: return true
        }
    }

    @State private var selectedTab: BottomTab = .main
    @State private var activePage: PageContext = .terminal

    private var tabBinding: Binding<BottomTab> {
        Binding(
            get: { selectedTab },
            set: { newTab in
                hapticFeedback()
                if newTab == selectedTab {
                    router.popToRoot()
                } else {
                    selectedTab = newTab
                    router.popToRoot()
                }
            }
        )
    }

    var body: some View {
        ZStack {
            TabView(selection: tabBinding) {
                // MARK: - ACTIVITY
                NavigationStack(path: $router.path) {
                    ActivityView(activePage: $activePage, selectedTab: $selectedTab)
                        .withRouterDestinations(router: router)
                }
                .toolbar(isTabBarHidden ? .hidden : .visible, for: .tabBar)
                .animation(.default, value: isTabBarHidden)
                .tabItem {
                    Image(uiImage: Self.tabAssetImage("Logo"))
                    Text("Activity")
                }
                .tag(BottomTab.activity)

                // MARK: - MAIN (context-aware)
                NavigationStack(path: $router.path) {
                    mainContentView(for: activePage)
                        .withRouterDestinations(router: router)
                }
                .toolbar(isTabBarHidden ? .hidden : .visible, for: .tabBar)
                .animation(.default, value: isTabBarHidden)
                .tabItem {
                    Image(uiImage: Self.tabSymbolImage("arrow.up.arrow.down"))
                    Text(activePage.title)
                }
                .tag(BottomTab.main)

                // MARK: - PRO
                NavigationStack(path: $router.path) {
                    proContentView(for: activePage)
                        .withRouterDestinations(router: router)
                }
                .toolbar(isTabBarHidden ? .hidden : .visible, for: .tabBar)
                .animation(.default, value: isTabBarHidden)
                .tabItem {
                    Image(uiImage: Self.tabSymbolImage("chart.line.uptrend.xyaxis"))
                    Text("Pro")
                }
                .tag(BottomTab.pro)
            }
            .tint(Color(hex: "33FFEB"))
            .environment(\.openSidebar, { showSidebar = true })

            // MARK: - Floating Button (Terminal)
            if selectedTab == .main && router.path.last == .oldTerminal {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        FloatingPlusButton(color: .colorPrimary1) {
                            NotificationCenter.default.post(
                                name: Notification.Name("didTapTerminalFloatingButton"),
                                object: nil
                            )
                        }
                        .padding(.trailing, 16)
                    }
                    .padding(.bottom, tabBarStaticHeight + normalizeHeight(20))
                }
                .zIndex(101)
                .transition(.scale.combined(with: .opacity))
            }

            // MARK: - Side Menu
            SideMenuView(
                isShowing: $showSidebar,
                activePage: $activePage,
                selectedTab: $selectedTab
            )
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
                ToastMessageView(title: toastTitle, message: toastMessage)
                    .transition(.move(edge: .top).combined(with: .opacity))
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
                withAnimation { self.showToast = true }
                userVM.getUnreadNotificationCount()
            }
        }
        .onAppear {
            configureTabBarAppearance()
            notificationsVM.requestPermissionAndRegister()
        }
        .background(Color.colorSurfaceDark3.ignoresSafeArea())
        .preferredColorScheme(selectedColorScheme)
    }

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

    // MARK: - Content Builders

    @ViewBuilder
    private func mainContentView(for page: PageContext) -> some View {
        switch page {
        case .terminal: NewTerminalView()
        case .signal: Signal(onOpenMarket: {})
        case .cryptoMarket: Market()
        case .lfa: LFAGame()
        case .rift: Text("Rift View")
        case .fall: Text("Fall View")
        }
    }

    @ViewBuilder
    private func proContentView(for page: PageContext) -> some View {
        switch page {
        case .terminal: Text("Terminal PRO View")
        case .signal: Text("Signal PRO View")
        case .cryptoMarket: Text("Market Pro View")
        case .lfa: Text("LFA PRO View")
        case .rift: Text("Rift PRO View")
        case .fall: Text("Fall PRO View")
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

