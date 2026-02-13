//
//  TerminalTabs.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

enum TerminalTab: String, CaseIterable {
    case merchants = "Merchants"
    case time = "Time"
    case camel = "Camel"
}

struct TerminalTabs: View {
    @EnvironmentObject var router: MainFlowRouter
    @Binding var selectedTab: TerminalTab
    var body: some View {
        HStack(spacing: 0) {

            // MARK: - Merchants Button
            Button {
                hapticFeedback()
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTab = .merchants
                }
            } label: {
                HStack {

                    Image("flash")
                        .foregroundStyle(
                            textGradient(isSelected: selectedTab == .merchants)
                        )

                    Text("Merchants")
                        .font(.inter(11, weight: .semibold))
                        .foregroundStyle(
                            textGradient(isSelected: selectedTab == .merchants)
                        )
                }
                .modifier(
                    TerminalTabBackground(
                        isSelected: selectedTab == .merchants
                    )
                )
            }

            // MARK: - Time Button
            Button {
                hapticFeedback()
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTab = .time
                }
            } label: {
                HStack {
                    Image("notification")
                        .foregroundStyle(
                            textGradient(isSelected: selectedTab == .time)
                        )

                    Text("Time")
                        .font(.inter(11, weight: .semibold))
                        .foregroundStyle(
                            textGradient(isSelected: selectedTab == .time)
                        )
                }
                .modifier(
                    TerminalTabBackground(isSelected: selectedTab == .time)
                )
            }

            // MARK: - Camel Button
            Button {
                hapticFeedback()
                router.pushOldTerminal()
            } label: {
                HStack {
                    Image("update_left")
                        .foregroundStyle(
                            textGradient(isSelected: selectedTab == .camel)
                        )

                    Text("Camel")
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(
                            textGradient(isSelected: selectedTab == .camel)
                        )
                }
                .modifier(
                    TerminalTabBackground(isSelected: selectedTab == .camel)
                )
            }
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "000000").opacity(0.2))
        )
    }

    func textGradient(isSelected: Bool) -> Color {
        if isSelected {
            return Color(hex: "#20FFEA")
        } else {
            return .colorTextDark.opacity(0.6)
        }
    }
}

struct TerminalTabBackground: ViewModifier {
    var isSelected: Bool

    func body(content: Content) -> some View {
        content
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(hex: "031822"))
                    } else {
                        Color.clear
                    }
                }
            )
    }
}

#Preview {
    ZStack {
        Color.colorTabBar
            .ignoresSafeArea()
        TerminalTabs(selectedTab: .constant(.merchants))
            .padding(.horizontal, normalizeWidth(16))
    }

}
