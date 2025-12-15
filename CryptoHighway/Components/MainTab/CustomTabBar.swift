//
//  CustomTabBar.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct CustomTabBar: View {
    let tabs: [MainTabView.TabID]
    @Binding var selected: MainTabView.TabID
    @Binding var showSwitchMenu: Bool
    @Binding var showGameMenu: Bool
    var onTapSilkroadCenter: () -> Void
    var onTapGame: () -> Void
    var onLongPressSilkroadCenter: () -> Void
    var onLongPressGame: () -> Void
    var onTapStandard: (MainTabView.TabID) -> Void
    var mode: MainTabView.SuiteMode
    
    var onSelectGame: (MainTabView.GameSelection) -> Void
    var onSelectSuite: (MainTabView.SuiteMode) -> Void
    
    let selectedGame: MainTabView.GameSelection
    
    private var isMenuPresented: Bool { showSwitchMenu }
    private var isGameMenuPresented: Bool { showGameMenu }
    
    var body: some View {
        ZStack(alignment: .bottom){
            HStack(spacing: 0) {
                ForEach(tabs, id: \.self) { tab in
                    TabButton(
                        tab: tab,
                        isSelected: selected == tab,
                        mode: mode,
                        isMenuPresented: isMenuPresented,
                        onTap: {
                            if tab == .silkroad || tab == .cryptohighway {
                                onTapSilkroadCenter()
                            } else if tab == .game {
                                onTapGame()
                            } else {
                                onTapStandard(tab)
                            }
                        },
                        onLongPress: {
                            if tab == .silkroad || tab == .cryptohighway {
                                onLongPressSilkroadCenter()
                            } else if tab == .game {
                                onLongPressGame()
                            }
                        }
                    )
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: MainTabView.tabBarStaticHeight)
            .padding(.horizontal)
            .background(Color.colorSurfaceDark.ignoresSafeArea(edges: .bottom)
            )
            .overlay(alignment: .bottom) {
                if showSwitchMenu {
                    // HESAPLAMA ÇOK BASİTLEŞTİ
                    let bottomOffset = MainTabView.tabBarStaticHeight
                    
                    SuiteSwitchMenu(
                        isPresented: $showSwitchMenu,
                        currentMode: mode,
                        onSelectSilkroad: { onSelectSuite(.gaming) },
                        onSelectCrypto: { onSelectSuite(.crypto) }
                    )
                    .offset(y: -bottomOffset)
                }
            }
            .overlay(alignment: .bottomLeading) {
                if showGameMenu {
                    // HESAPLAMA ÇOK BASİTLEŞTİ
                    let bottomOffset = MainTabView.tabBarStaticHeight
                    
                    GameSelectionMenu(
                        isPresented: $showGameMenu,
                        selectedGame: selectedGame,
                        onSelectMineRift: { onSelectGame(.mineRift) },
                        onSelectPVPArena: { onSelectGame(.fightArena) },
                        onSelectMergeFall: { onSelectGame(.mergeFall) },
                        onSelectMarket: { onSelectGame(.market) }
                    )
                    .offset(y: -bottomOffset)
                }
            }
        }
    }
}

struct TabButton: View {
    let tab: MainTabView.TabID
    let isSelected: Bool
    let mode: MainTabView.SuiteMode
    let isMenuPresented: Bool
    let onTap: () -> Void
    let onLongPress: () -> Void
    
    var body: some View {
        content
            .onTapGesture {
                onTap()
            }
            .onLongPressGesture {
                onLongPress()
            }
    }
    
    @ViewBuilder
    private var content: some View {
        if tab == .silkroad || tab == .cryptohighway {
            SilkroadCenterItem(icon: tab.icon, mode: mode, isMenuPresented: isMenuPresented)
        } else if tab == .game {
            StandardTabItem(
                title: tab.title,
                icon: tab.icon,
                isSelected: isSelected,
                mode: mode
            )
            .frame(maxHeight: .infinity)
        } else {
            StandardTabItem(
                title: tab.title,
                icon: tab.icon,
                isSelected: isSelected,
                mode: mode
            )
            .frame(maxHeight: .infinity)
        }
    }
}
