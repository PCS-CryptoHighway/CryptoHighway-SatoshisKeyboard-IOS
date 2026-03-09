//
//  CustomTabBar.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

private let tabSelectedColor = Color(hex: "33FFEB")

struct NewCustomTabBar: View {
    @Binding var selectedTab: BottomTab
    let activePage: PageContext

    var onTapActivity: () -> Void
    var onTapMain: () -> Void
    var onTapPro: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.colorTextDark.opacity(0.05))
                .padding(.bottom, normalizeHeight(10))

            HStack(spacing: 0) {

                // 1. ACTIVITY (SOL) — asset image
                TabBarItem(
                    icon: "Logo",
                    title: "Activity",
                    isSystemImage: false,
                    isSelected: selectedTab == .activity,
                    onTap: onTapActivity
                )

                // 2. MAIN CONTEXT (ORTA) — SF Symbol
                TabBarItem(
                    icon: "arrow.up.arrow.down",
                    title: activePage.title,
                    isSystemImage: true,
                    isSelected: selectedTab == .main,
                    onTap: onTapMain
                )

                // 3. PRO (SAĞ) — SF Symbol
                TabBarItem(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Pro",
                    isSystemImage: true,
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

struct TabBarItem: View {
    let icon: String
    let title: String
    let isSystemImage: Bool
    let isSelected: Bool
    let onTap: () -> Void

    @State private var bounceCounter = 0

    var body: some View {
        Button(action: {
            hapticFeedback()
            onTap()
        }) {
            VStack(spacing: normalizeHeight(8)) {
                if isSystemImage {
                    Image(systemName: icon)
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: normalizeWidth(20),
                            height: normalizeWidth(20)
                        )
                        .symbolEffect(.bounce, value: bounceCounter)
                        .foregroundStyle(
                            isSelected ? tabSelectedColor : .colorTextDark
                        )
                } else {
                    Image(icon)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: normalizeWidth(20),
                            height: normalizeWidth(20)
                        )
                        .foregroundStyle(
                            isSelected ? tabSelectedColor : .colorTextDark
                        )
                }

                Text(title)
                    .font(.inter(11, weight: .medium))
                    .foregroundStyle(
                        isSelected ? tabSelectedColor : .colorTextDark
                    )
            }
            .frame(maxWidth: .infinity)
        }
        .onChange(of: isSelected) { _, newValue in
            if newValue { bounceCounter += 1 }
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
