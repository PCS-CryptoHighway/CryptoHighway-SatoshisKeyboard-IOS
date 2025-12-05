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

    @StateObject private var userVM = UserViewModel()
    @StateObject private var pricesVM = PricesViewModel()
    @StateObject private var storeItemsVM = StoreItemsViewModel()
    @StateObject private var friendsVM = FriendsViewModel()
    @StateObject private var walletVM = WalletViewModel()
    @StateObject private var binanceVM = BinanceViewModel()
    @StateObject private var orderVM = OrderViewModel()
    @StateObject private var signalVM = SignalViewModel()
    @StateObject private var positionsVM = PositionsViewModel()
    @StateObject private var favoritesVM = FavoritesViewModel()
    @StateObject private var symbolSearchVM = SymbolSearchViewModel()
    @StateObject private var authVM = AuthViewModel()
    @StateObject private var caravanVM = CaravanViewModel()
    @StateObject private var caravanTopupsVM = CaravanTopupsViewModel()
    @StateObject private var leaderBoardVM = LeaderBoardViewModel()
    @StateObject private var clickVM = ClickViewModel()

    // İki farklı suite
    enum SuiteMode: Equatable { case gaming, crypto }

    // Game alt seçimleri
    enum GameSelection: Equatable {
        case mineRift, fightArena, mergeFall, market
    }

    // Tüm olası tab kimlikleri (6 adet)
    enum TabID: Hashable, CaseIterable {
        case signal, silkroad, game
        case cryptohighway, cryptomarket

        var title: String {
            switch self {
            case .game: return "Game"
            case .silkroad: return "Silkroad"
            case .signal: return "Signal"
            case .cryptohighway: return "CryptoHighway"
            case .cryptomarket: return "CryptoMarket"
            }
        }

        var icon: String {
            switch self {
            case .game: return "JoystickIcon"
            case .silkroad: return "CaretDownFill"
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
    @State private var selectedGame: GameSelection = .market

    static let tabBarStaticHeight: CGFloat = normalizeHeight(72)

    private var currentTabs: [TabID] {
        mode == .gaming ? gamingTabs : cryptoTabs
    }

//    private func resetNavigationToRoot() {
//        guard !router.path.isEmpty else { return }
//        router.path.removeLast(router.path.count)
//    }

    var body: some View {
        NavigationStack(path: $router.path) {  // ← EN DIŞTA OLMALI!
            GeometryReader { geo in
                VStack(spacing: 0) {
                    // İçerik
                    Group {
                        switch selected {
                        case .game:
                            switch selectedGame {
                            case .mineRift:
                                MineRift()
                            case .fightArena:
                                FightArena()
                            case .mergeFall:
                                MergeFall()
                            case .market:
                                Market()
                            }
                        case .silkroad: Silkroad()
                        case .signal: Signal(onOpenMarket: {
                            mode = .gaming
                            selected = .game
                            selectedGame = .market
                        })
                        case .cryptohighway: CryptoHighwayHome()
                        case .cryptomarket: CryptoMarket()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .environment(\.suiteMode, mode)
                    .ignoresSafeArea(.container, edges: .bottom)
                    .onPreferenceChange(TabBarHiddenKey.self) { isHidden in
                        withAnimation {
                            self.isTabBarHidden = isHidden
                        }
                    }

                    // Tab bar
                    CustomTabBar(
                        tabs: currentTabs,
                        selected: $selected,
                        showSwitchMenu: $showSwitchMenu,
                        showGameMenu: $showGameMenu,
                        onTapSilkroadCenter: {
                            // Menü açıksa tap ile kapat, değilse sayfa geçişi yap
                            showGameMenu = false
                            if showSwitchMenu {
                                withAnimation(.easeInOut) {
                                    showSwitchMenu = false
                                }
                                return
                            }
                            
                            let newTab: TabID = mode == .gaming ? .silkroad : .cryptohighway
                            selected = newTab
                        },
                        onTapGame: {
                            // Tap ile game sayfasına geçiş
                            showSwitchMenu = false
                            if showGameMenu {
                                withAnimation(.easeInOut) {
                                    showGameMenu = false
                                }
                                return
                            }
                            selected = .game
                        },
                        onLongPressSilkroadCenter: {
                            // Long press ile menü açılması
                            showSwitchMenu.toggle()
                            showGameMenu = false
                        },
                        onLongPressGame: {
                            // Long press ile game menü açılması
                            showGameMenu.toggle()
                            showSwitchMenu = false
                        },
                        onTapStandard: { tab in
                            showSwitchMenu = false
                            showGameMenu = false
                            selected = tab
                        },
                        mode: mode,
                        onSelectGame: { game in
                            withAnimation(
                                .spring(response: 0.25, dampingFraction: 0.9)
                            ) {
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
                            }
                        },
                        selectedGame: selectedGame
                    )
                    .offset(
                        y: isTabBarHidden
                            ? (MainTabView.tabBarStaticHeight
                                + geo.safeAreaInsets.bottom + 20) : 0
                    )
                }
                .ignoresSafeArea(edges: .bottom)
                .background(Color.colorBackgroundDark.ignoresSafeArea())
                .environmentObject(userVM)
                .environmentObject(pricesVM)
                .environmentObject(storeItemsVM)
                .environmentObject(friendsVM)
                .environmentObject(walletVM)
                .environmentObject(binanceVM)
                .environmentObject(orderVM)
                .environmentObject(signalVM)
                .environmentObject(positionsVM)
                .environmentObject(favoritesVM)
                .environmentObject(symbolSearchVM)
                .environmentObject(authVM)
                .environmentObject(caravanVM)
                .environmentObject(caravanTopupsVM)
                .environmentObject(leaderBoardVM)
                .environmentObject(clickVM)
            }
            .navigationDestination(for: MainFlowRouter.Screen.self) { screen in
                router.destinationView(for: screen)
                    .environmentObject(userVM)
                    .environmentObject(pricesVM)
                    .environmentObject(storeItemsVM)
                    .environmentObject(friendsVM)
                    .environmentObject(walletVM)
                    .environmentObject(binanceVM)
                    .environmentObject(orderVM)
                    .environmentObject(signalVM)
                    .environmentObject(positionsVM)
                    .environmentObject(favoritesVM)
                    .environmentObject(symbolSearchVM)
                    .environmentObject(authVM)
                    .environmentObject(caravanVM)
                    .environmentObject(caravanTopupsVM)
                    .environmentObject(leaderBoardVM)
                    .environmentObject(clickVM)
                    .environmentObject(router)
            }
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
