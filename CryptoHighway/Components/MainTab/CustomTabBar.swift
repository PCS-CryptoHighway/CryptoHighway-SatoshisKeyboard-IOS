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
    var onTapSilkroadCenter: () -> Void
    var onTapGame: () -> Void
    var onLongPressSilkroadCenter: () -> Void
    var onLongPressGame: () -> Void
    var onTapStandard: (MainTabView.TabID) -> Void
    var mode: MainTabView.SuiteMode
    var isMenuPresented: Bool
    var isGameMenuPresented: Bool
    
    var body: some View {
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
        .frame(height: normalizeHeight(72))
        .padding(.horizontal)
        .background(
            Color.colorSurfaceDark
                .ignoresSafeArea(edges: .bottom)
        )
        .background(
            GeometryReader{ geo in
                Color.clear
                    .preference(key: TabBarHeightKey.self, value: geo.size.height)
            }
        )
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

// MARK: - PreferenceKey for Tab Bar Height
struct TabBarHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
