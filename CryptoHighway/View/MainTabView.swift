//
//  MainTabView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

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

    // İki farklı suite
    enum SuiteMode: Equatable {
        case gaming, crypto, mineRift, mergeFall, lfaGame, fightArena
    }

    // Game alt seçimleri
    enum GameSelection: String, Equatable {
        case market
    }

    // Tüm olası tab kimlikleri (6 adet)
    enum TabID: Hashable, CaseIterable {
        case signal, silkroad, game
        case cryptohighway, cryptomarket

        var title: String {
            switch self {
            case .game: return "Market"
            case .silkroad: return "Silkroad"
            case .signal: return "Signal"
            case .cryptohighway: return "CryptoHighway"
            case .cryptomarket: return "CryptoMarket"
            }
        }

        var icon: String {
            switch self {
            case .game: return "ChartBar"
            case .silkroad: return "cryptohighway2"
            case .signal: return "signals"
            case .cryptohighway: return "cryptohighway2"
            case .cryptomarket: return "ChartBar"
            }
        }
    }

    // Mevcut suite’e göre gösterilecek 3’lü set
    private var gamingTabs: [TabID] { [.signal, .silkroad, .game] }
    private var cryptoTabs: [TabID] {
        [.signal, .cryptohighway, .cryptomarket]
    }

    @State private var mode: SuiteMode = .gaming
    @State private var selected: TabID = .silkroad
    @State private var showSwitchMenu = false
    @State private var showGameMenu = false
    @AppStorage("savedSelectedGame") private var selectedGame: GameSelection =
        .market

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
        normalizeHeight(72)
    }

    private var currentTabs: [TabID] {
        switch mode {
        case .gaming: return gamingTabs
        case .crypto: return cryptoTabs
        case .lfaGame, .fightArena, .mergeFall, .mineRift: return gamingTabs
        }
    }

    @AppStorage("lfaScreenPosition") private var lfaPosition:
        ScreenPositionOption = .bottomCenter
    @AppStorage("lfaAppearanceMode") private var lfaAppearance:
        AppearanceOption = .everywhere

    private var shouldShowLFAButton: Bool {
        // 1. Eğer menüler açıksa buton kesinlikle gizli olsun
        if showSwitchMenu || showGameMenu { return false }

        // 2. Kullanıcının seçimine göre karar ver
        switch lfaAppearance {
        case .hidden:
            return false  // Asla gösterme

        case .signalOnly:
            return selected == .signal && router.path.isEmpty // Sadece 'Signal' tabındaysan göster

        case .everywhere:
            return true  // Her yerde göster
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {

                // MARK: - CONTENT AREA
                // NavigationStack'i buradan kaldırdık ve aşağıda her case'in içine koyduk.
                Group {
                    switch selected {
                    case .game:
                        NavigationStack(path: $router.path) {
                            switch selectedGame {
                            case .market:
                                Market {
                                    mode = .gaming
                                    selected = .silkroad
                                }
                                .withRouterDestinations(router: router)
                            }
                        }

                    case .silkroad:
                        NavigationStack(path: $router.path) {
                            Silkroad()
                                .withRouterDestinations(router: router)
                        }

                    case .signal:
                        NavigationStack(path: $router.path) {
                            Signal(onOpenMarket: {
                                mode = .gaming
                                selected = .game
                                selectedGame = .market
                            })
                            .withRouterDestinations(router: router)
                        }

                    case .cryptohighway:
                        NavigationStack(path: $router.path) {
                            CryptoHighwayHome()
                                .withRouterDestinations(router: router)
                        }

                    case .cryptomarket:
                        NavigationStack(path: $router.path) {
                            CryptoMarket()
                                .withRouterDestinations(router: router)
                        }
                    }
                }
                .id(selected)  // KİLİT NOKTA: Tab değişince eski stack'i yok et.
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .environment(\.suiteMode, mode)
                .onPreferenceChange(TabBarHiddenKey.self) { isHidden in
                    withAnimation {
                        self.isTabBarHidden = isHidden
                    }
                }

                // MARK: - CUSTOM TAB BAR & MENUS
                CustomTabBar(
                    tabs: currentTabs,
                    selected: $selected,
                    showSwitchMenu: $showSwitchMenu,
                    showGameMenu: $showGameMenu,
                    onTapSilkroadCenter: {
                        showGameMenu = false
                        if showSwitchMenu {
                            withAnimation(.easeInOut) {
                                showSwitchMenu = false
                            }
                            return
                        }
                        let targetTab: TabID =
                            (mode == .crypto) ? .cryptohighway : .silkroad

                        if selected == targetTab {
                            // Zaten oradaysak root'a dön
                            router.popToRoot()
                        } else {
                            // Değilsek önce geç, sonra root'a dön (temiz başlangıç)
                            selected = targetTab
                            router.popToRoot()
                        }
                    },
                    onTapGame: {
                        showSwitchMenu = false
                        if showGameMenu {
                            withAnimation(.easeInOut) {
                                showGameMenu = false
                            }
                            return
                        }
                        if selected == .game {
                            router.popToRoot()
                        } else {
                            selected = .game
                            router.popToRoot()
                        }
                    },
                    onLongPressSilkroadCenter: {
                        withAnimation {
                            showSwitchMenu = true
                        }
                        showGameMenu = false
                    },
                    onLongPressGame: {
                        // showGameMenu = true
                        // showSwitchMenu = false
                    },
                    onTapStandard: { tab in
                        showSwitchMenu = false
                        showGameMenu = false
                        if selected == tab {
                            router.popToRoot()
                        } else {
                            selected = tab
                            router.popToRoot()
                        }
                    },
                    mode: mode,
                    onSelectGame: { game in
                        withAnimation(
                            .spring(response: 0.25, dampingFraction: 0.9)
                        ) {
                            // Oyun değiştiğinde temizle
                            if selected == .game && selectedGame != game {
                                router.popToRoot()
                            }

                            selected = .game
                            selectedGame = game
                            showGameMenu = false
                        }
                    },
                    onSelectSuite: { newMode in
                        withAnimation(.easeInOut) {
                            mode = newMode
                            selected =
                                (newMode == .gaming)
                                ? .silkroad : .cryptohighway
                            // Suite değişince kesinlikle path temizlenmeli
                            router.popToRoot()
                        }
                    },
                    selectedGame: selectedGame
                )
                .zIndex(100)
                .allowsHitTesting(true)

                if showSwitchMenu {
                    SuiteSwitchMenu(
                        isPresented: $showSwitchMenu,
                        currentMode: mode,
                        onSelectMode: { newMode in
                            onSelectSuiteFromMenu(newMode)
                        }
                    )
                    .zIndex(200)
                    .offset(
                        y: -(tabBarStaticHeight)
                    )
                }

                if showGameMenu {
                    GameSelectionMenu(
                        isPresented: $showGameMenu,
                        selectedGame: selectedGame,
                        onSelectMarket: { selectGame(.market) }
                    )
                    .zIndex(200)
                    .offset(
                        y: -(tabBarStaticHeight)
                    )
                }
            }
            .overlay(alignment: lfaPosition.alignment) {
                if shouldShowLFAButton {
                    LFAButton()
                        .rotationEffect(lfaPosition.rotation)
                        .padding(.horizontal)
                        .safeAreaPadding(.bottom)
                        .zIndex(90)
                }
            }
            .overlay(alignment: .center) {
                if lfaStore.isOverlayVisible {
                    OnegetsuOverlay(store: lfaStore)
                        .ignoresSafeArea()  // tüm ekranın üstüne otursun
                        .transition(.opacity)
                        .allowsHitTesting(true)
                }
            }
            .ignoresSafeArea(edges: .bottom)
            .background(Color.colorSurfaceDark3.ignoresSafeArea())
            .preferredColorScheme(selectedColorScheme)
        }
    }

    private func selectGame(_ game: GameSelection) {
        withAnimation {
            selected = .game
            selectedGame = game
            showGameMenu = false
        }
    }

    private func onSelectSuiteFromMenu(_ newMode: SuiteMode) {
        withAnimation(.easeInOut) {
            mode = newMode
            switch newMode {
            case .crypto:
                selected = .cryptohighway
            case .gaming, .fightArena, .lfaGame, .mergeFall, .mineRift:
                selected = .silkroad
            }
            router.popToRoot()
            showSwitchMenu = false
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

// SuiteMode'u Environment'a eklemek için bir anahtar oluşturuyoruz.
private struct SuiteModeKey: EnvironmentKey {
    // Varsayılan bir değer belirtmemiz gerekiyor.
    static let defaultValue: MainTabView.SuiteMode = .gaming
}

// EnvironmentValues'a kolay erişim için bir uzantı yazıyoruz.
extension EnvironmentValues {
    var suiteMode: MainTabView.SuiteMode {
        get { self[SuiteModeKey.self] }
        set { self[SuiteModeKey.self] = newValue }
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
