//
//  MainTabView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var router: MainFlowRouter
    
    // İki farklı suite
    enum SuiteMode: Equatable { case gaming, crypto }
    
    // Game alt seçimleri
    enum GameSelection: Equatable { case mineRift, pvpArena, mergeFall }
    
    // Tüm olası tab kimlikleri (6 adet)
    enum TabID: Hashable, CaseIterable {
        case game, silkroad, market
        case signal, cryptohighway, cryptomarket
        
        var title: String {
            switch self {
            case .game:            return "Game"
            case .silkroad:        return "Silkroad"
            case .market:          return "Market"
            case .signal:          return "Signal"
            case .cryptohighway:   return "CryptoHighway"
            case .cryptomarket:    return "CryptoMarket"
            }
        }
        
        var icon: String {
            switch self {
            case .game:            return "JoystickIcon"
            case .silkroad:        return "CaretDownFill"
            case .market:          return "ChartBar"
            case .signal:          return "signals"
            case .cryptohighway:   return "cryptohighway2"
            case .cryptomarket:    return "ChartBar"
            }
        }
    }
    
    // Mevcut suite’e göre gösterilecek 3’lü set
    private var gamingTabs: [TabID] { [.game, .silkroad, .market] }
    private var cryptoTabs: [TabID] { [.signal, .cryptohighway, .cryptomarket] }
    
    @State private var mode: SuiteMode = .gaming
    @State private var selected: TabID = .silkroad
    @State private var showSwitchMenu = false
    @State private var showGameMenu = false
    @State private var selectedGame: GameSelection = .mineRift
    
    private var currentTabs: [TabID] {
        mode == .gaming ? gamingTabs : cryptoTabs
    }
    
    private func resetNavigationToRoot() {
        router.path = NavigationPath()
    }
    
    
    
    var body: some View {
        VStack(spacing: 0) {
            // İçerik
            NavigationStack(path: $router.path){
                Group {
                    switch selected {
                    case .game:
                        switch selectedGame {
                        case .mineRift:
                            MineRift()
                        case .pvpArena:
                            PVPArena()
                        case .mergeFall:
                            MergeFall()
                        }
                    case .silkroad:        Silkroad()
                    case .market:          Market()
                    case .signal:          Signal()
                    case .cryptohighway:   CryptoHighwayHome()
                    case .cryptomarket:    CryptoMarket()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .navigationDestination(for: MainFlowRouter.Screen.self, destination: router.destinationView)
            }
            .ignoresSafeArea(.container, edges: .bottom)
            
            // Tab bar
            CustomTabBar(
                tabs: currentTabs,
                selected: $selected,
                onTapSilkroadCenter: {
                    // Menü açıksa tap ile kapat, değilse sayfa geçişi yap
                    showGameMenu = false
                    if showSwitchMenu {
                        withAnimation(.easeInOut) {
                            showSwitchMenu = false
                        }
                        return
                    }
                        resetNavigationToRoot()
                    if mode == .gaming {
                        selected = .silkroad
                    } else {
                        selected = .cryptohighway
                    }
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
                        resetNavigationToRoot()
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
                    resetNavigationToRoot()
                    selected = tab
                },
                mode: mode,
                isMenuPresented: showSwitchMenu,
                isGameMenuPresented: showGameMenu
            )
        }
        .ignoresSafeArea(edges: .bottom)
        .overlay {
            if showSwitchMenu || showGameMenu {
                // Transparent overlay that allows taps to pass through to tab bar
                Color.clear
                    .contentShape(Rectangle())
                    .allowsHitTesting(false)
            }
        }
        .overlay(alignment: .bottom) {
            if showSwitchMenu {
                VStack {
                    Spacer()
                    SuiteSwitchMenu(
                        isPresented: $showSwitchMenu,
                        currentMode: mode,
                        onSelectSilkroad: {
                            withAnimation(.easeInOut) {
                                        resetNavigationToRoot()
                                mode = .gaming
                                selected = .silkroad
                            }
                        },
                        onSelectCrypto: {
                            withAnimation(.easeInOut) {
                                        resetNavigationToRoot()
                                mode = .crypto
                                selected = .cryptohighway
                            }
                        }
                    )
                    .frame(height: normalizeHeight(200))
                    .padding(.bottom, normalizeHeight(10))
                }
            }
        }
        .overlay(alignment: .bottomLeading) {
            if showGameMenu {
                VStack {
                    Spacer()
                    HStack {
                        GameSelectionMenu(
                            isPresented: $showGameMenu,
                            selectedGame: selectedGame,
                            onSelectMineRift: {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                                        resetNavigationToRoot()
                                    selected = .game
                                    selectedGame = .mineRift
                                    showGameMenu = false
                                }
                            },
                            onSelectPVPArena: {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                                        resetNavigationToRoot()
                                    selected = .game
                                    selectedGame = .pvpArena
                                    showGameMenu = false
                                }
                            },
                            onSelectMergeFall: {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                                        resetNavigationToRoot()
                                    selected = .game
                                    selectedGame = .mergeFall
                                    showGameMenu = false
                                }
                            }
                        )
                        .frame(height: normalizeHeight(200))
                        Spacer()
                    }
                    .padding(.bottom, normalizeHeight(10))
                }
            }
        }
    }
}

