//
//  CustomTabBar.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct NewCustomTabBar: View {
    @Binding var selectedTab: BottomTab
    let activePage: PageContext  // Orta butonun ikonunu belirler

    var onTapActivity: () -> Void
    var onTapMain: () -> Void
    var onTapPro: () -> Void

    var body: some View {
        VStack(spacing: 0){
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.colorTextDark.opacity(0.05))
                .padding(.bottom, normalizeHeight(10))
            
            HStack(spacing: 0) {

                // 1. ACTIVITY BUTTON (SOL)
                TabBarItem(
                    icon: selectedTab == .activity
                        ? "activityButtonActive" : "activityButton",
                    title: "Activity",
                    isSelected: selectedTab == .activity,
                    onTap: onTapActivity
                )

                // 2. MAIN CONTEXT BUTTON (ORTA)
                TabBarItem(
                    icon: selectedTab == .main
                        ? activePage.iconActive : activePage.icon,
                    title: activePage.title,
                    isSelected: selectedTab == .main,
                    onTap: onTapMain
                )

                // 3. PRO BUTTON (SAĞ)
                TabBarItem(
                    icon: selectedTab == .pro ? "proButtonActive" : "proButton",
                    title: "Pro",
                    isSelected: selectedTab == .pro,
                    onTap: onTapPro
                )
            }
        }
        
        .background(
            Color.colorTabBar
                .ignoresSafeArea(edges: .bottom)
        )

    }
}

// Standart buton yapısı
struct TabBarItem: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            hapticFeedback()
            onTap()
        }) {
            VStack(spacing: normalizeHeight(8)) {
                Image(icon)
                    .resizable()
                    .frame(
                        width: normalizeWidth(20),
                        height: normalizeWidth(20)
                    )

                Text(title)
                    .font(.inter(11, weight: .medium))
                    .foregroundColor(
                        isSelected ? .newPrimary : .newPrimaryDisabled
                    )
            }
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        Color.colorTabBar
            .ignoresSafeArea()

        NewCustomTabBar(selectedTab: .constant(.main), activePage: .terminal) {
            //
        } onTapMain: {
            //
        } onTapPro: {
            //
        }
    }
}
