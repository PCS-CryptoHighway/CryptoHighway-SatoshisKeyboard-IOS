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

    private var height: CGFloat {
        normalizeHeight(72)
    }

    private var isMenuPresented: Bool { showSwitchMenu }
    private var isGameMenuPresented: Bool { showGameMenu }

    var body: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 0) {
                ForEach(tabs, id: \.self) { tab in
                    TabButton(
                        tab: tab,
                        selected: $selected,
                        mode: mode,
                        isMenuPresented: $showSwitchMenu,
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
            .frame(height: height)
            .padding(.horizontal)
            .background(
                Color.colorSurfaceDark
                    .frame(height: height)
                    .ignoresSafeArea(edges: .bottom)
                    .allowsHitTesting(false), alignment: .bottom
            )
        }
    }
}

struct TabButton: View {
    let tab: MainTabView.TabID
    @Binding var selected: MainTabView.TabID
    let mode: MainTabView.SuiteMode
    @Binding var isMenuPresented: Bool
    let onTap: () -> Void
    let onLongPress: () -> Void

    private var isSelected: Bool {
        selected == tab
    }

    var body: some View {
        content
            .contentShape(Rectangle())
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
            SilkroadCenterItem(
                icon: tab.icon,
                mode: mode,
                isMenuPresented: $isMenuPresented
            )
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
