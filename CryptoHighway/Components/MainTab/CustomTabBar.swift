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

    var height: CGFloat { normalizeHeight(75) }

    var body: some View {
        HStack(spacing: 0) {

            // 1. ACTIVITY BUTTON (SOL)
            TabBarItem(
                icon: selectedTab == .activity ? "activityButtonActive" : "activityButton",
                title: "Activity",
                isSelected: selectedTab == .activity,
                onTap: onTapActivity
            )

            // 2. MAIN CONTEXT BUTTON (ORTA)
            TabBarItem(
                icon: selectedTab == .main ? activePage.iconActive : activePage.icon,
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
        .frame(height: height)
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
        Button(action: onTap) {
            VStack(spacing: 4) {
                Image(icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)

                Text(title)
                    .font(.caption)
                    .foregroundColor(isSelected ? .newPrimary : .newPrimaryDisabled)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

