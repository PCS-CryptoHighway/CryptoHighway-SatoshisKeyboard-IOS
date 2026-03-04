//
//  MainTabView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

enum BottomTab: Equatable {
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

    var icon: String {
        return "swapButton"
    }

    var iconActive: String {
        return "swapButtonActive"
    }

    var title: String {
        return self.rawValue.capitalized
    }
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
    @EnvironmentObject var notificationsPreferencesVM:
        NotificationsPreferencesViewModel
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @EnvironmentObject var pnlStatsVM: PnlStatsViewModel
    @EnvironmentObject var tradeVM: TradeViewModel

    @State private var showSwitchMenu = false
    @State private var showGameMenu = false

    @State private var showSidebar = false

    @State private var showToast: Bool = false
    @State private var toastTitle: String = ""
    @State private var toastMessage: String = ""

    @AppStorage("userThemePreference") private var themePreference: String =
        "dark"
    var selectedColorScheme: ColorScheme? {
        switch themePreference {
        case "dark":
            return .dark
        case "light":
            return .light
        default:
            return nil  // nil dönerse sistem ayarını (otomatik) kullanır
        }
    }

    var tabBarStaticHeight: CGFloat {
        normalizeHeight(65)
    }

    @AppStorage("lfaScreenPosition") private var lfaPosition:
        ScreenPositionOption = .bottomCenter
    @AppStorage("lfaAppearanceMode") private var lfaAppearance:
        AppearanceOption = .signalOnly

    private var shouldShowLFAButton: Bool {
        // 1. Eğer menüler açıksa buton kesinlikle gizli olsun
        if showSwitchMenu || showGameMenu || showSidebar { return false }

        // 2. Kullanıcının seçimine göre karar ver
        switch lfaAppearance {
        case .hidden:
            return false  // Asla gösterme

        case .signalOnly:
            return activePage == .signal && router.path.isEmpty  // Sadece 'Signal' tabındaysan göster

        case .everywhere:
            return true  // Her yerde göster
        }
    }

    @State private var selectedTab: BottomTab = .main
    @State private var activePage: PageContext = .terminal

    var body: some View {
        GeometryReader { geo in
            ZStack {

                // MARK: - CONTENT AREA
                // NavigationStack'i buradan kaldırdık ve aşağıda her case'in içine koyduk.
                Group {
                    switch selectedTab {
                    case .activity:
                        NavigationStack(path: $router.path) {
                            ActivityView(
                                activePage: $activePage,
                                selectedTab: $selectedTab
                            )
                            .withRouterDestinations(router: router)
                        }
                    case .main:
                        NavigationStack(path: $router.path) {
                            mainContentView(for: activePage)
                                .withRouterDestinations(router: router)
                        }

                    case .pro:
                        // SAĞ BUTON: Context-Aware Pro Sayfası
                        // O an hangi sayfadaysak onun Pro'su açılır.
                        NavigationStack(path: $router.path) {
                            proContentView(for: activePage)
                                .withRouterDestinations(router: router)
                        }
                    }
                }
            }
            .environment(\.openSidebar, { showSidebar = true })
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // MARK: - CUSTOM TAB BAR
            ZStack(alignment: .bottom) {
                VStack(spacing: 0) {
                    Spacer()
                    NewCustomTabBar(
                        selectedTab: $selectedTab,
                        activePage: activePage,  // Orta ikon için gerekli
                        onTapActivity: {
                            switchTab(to: .activity)
                        },
                        onTapMain: {
                            // Eğer zaten Main'deysek belki Sidebar açılır veya en başa döner
                            switchTab(to: .main)
                        },
                        onTapPro: {
                            switchTab(to: .pro)
                        }
                    )
                }
                .zIndex(100)
                .offset(y: isTabBarHidden ? 200 : 0)
                .allowsTightening(!isTabBarHidden)
                .animation(.easeInOut(duration: 0.3), value: isTabBarHidden)

                // Floating Button for Terminal
                if selectedTab == .main && router.path.last == .oldTerminal {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            FloatingPlusButton(color: .colorPrimary1) {
                                NotificationCenter.default.post(
                                    name: Notification.Name(
                                        "didTapTerminalFloatingButton"
                                    ),
                                    object: nil
                                )
                            }
                            .padding(.trailing, 16)
                        }
                        .padding(
                            .bottom,
                            tabBarStaticHeight + normalizeHeight(20)
                        )
                    }
                    .zIndex(101)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)

            SideMenuView(
                isShowing: $showSidebar,
                activePage: $activePage,
                selectedTab: $selectedTab
            )
        }
        .onPreferenceChange(TabBarHiddenKey.self) { shouldHide in
            self.isTabBarHidden = shouldHide
        }
        .overlay(alignment: .center) {
            if lfaStore.isOverlayVisible {
                OnegetsuOverlay(store: lfaStore)
                    .ignoresSafeArea()  // tüm ekranın üstüne otursun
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
                            withAnimation {
                                showToast = false
                            }
                        }
                    }
                    .onTapGesture {
                        withAnimation {
                            showToast = false
                        }
                    }
            }
        }
        .onReceive(
            NotificationCenter.default.publisher(for: .showInAppToast),
            perform: { notification in
                if let userInfo = notification.userInfo,
                    let title = userInfo["title"] as? String,
                    let message = userInfo["message"] as? String
                {
                    self.toastTitle = title
                    self.toastMessage = message
                    withAnimation {
                        self.showToast = true
                    }
                    userVM.getUnreadNotificationCount()
                }
            }
        )
        .onAppear {
            notificationsVM.requestPermissionAndRegister()
            UnityBridge.shared.onUnityHidden = {
                Task { @MainActor in
                    userVM.getUserWallet(forceRefresh: true)
                    // Set desired position IDs BEFORE reconnect so subscribeDesired()
                    // restores PnL streaming with the correct IDs.
                    let ids = positionsVM.openPositions.map(\.id)
                    RealTimeCenter.shared.service.subscribePnl(positionIds: ids)
                    RealTimeCenter.shared.reconnect()
                }
            }
        }
        .background(Color.colorSurfaceDark3.ignoresSafeArea())
        .preferredColorScheme(selectedColorScheme)
    }

    private func switchTab(to tab: BottomTab) {
        if selectedTab == tab {
            router.popToRoot()
        } else {
            selectedTab = tab
            router.popToRoot()
        }
    }
    @ViewBuilder
    private func mainContentView(for page: PageContext) -> some View {
        switch page {
        case .terminal:
            NewTerminalView()
        case .signal:
            Signal(onOpenMarket: {})
        case .cryptoMarket:
            Market()
        case .lfa:
            LFAGame()
        case .rift:
            Text("Rift View")
        case .fall:
            Text("Fall View")
        }
    }

    @ViewBuilder
    private func proContentView(for page: PageContext) -> some View {
        switch page {
        case .terminal:
            Text("Terminal PRO View")  // Terminal'in Pro ekranı
        case .signal:
            Text("Signal PRO View")
        case .cryptoMarket:
            Text("Market Pro View")  // Örnek: CryptoHighway'in Prosu Market olabilir
        case .lfa:
            Text("LFA PRO View")
        case .rift:
            Text("Rift PRO View")
        case .fall:
            Text("Fall PRO View")
        }
    }

}

// MARK: - Helper Extension
// Kod tekrarını önlemek için NavigationDestination'ı buraya aldık.
extension View {
    fileprivate func withRouterDestinations(router: MainFlowRouter) -> some View
    {
        self.navigationDestination(for: MainFlowRouter.Screen.self) { screen in
            router.destinationView(for: screen)
        }
    }
}

// Tab bar'ın görünürlüğünü yukarıya bildirmek için bir anahtar
struct TabBarHiddenKey: PreferenceKey {
    static var defaultValue: Bool = false

    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        // Hiyerarşideki herhangi bir view 'true' derse, sonuç 'true' olsun.
        value = value || nextValue()
    }
}

// MARK: - PageContext Environment Key
private struct PageContextKey: EnvironmentKey {
    static let defaultValue: PageContext = .terminal  // Varsayılan değer
}

extension EnvironmentValues {
    var pageContext: PageContext {
        get { self[PageContextKey.self] }
        set { self[PageContextKey.self] = newValue }
    }
}

// SwiftUI View'larında kullanmak için kısayol (Opsiyonel ama temiz durur)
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
