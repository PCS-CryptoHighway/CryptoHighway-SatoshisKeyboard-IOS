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

private struct TabItem {
    let tab: TerminalTab
    let image: String
    let title: String
    let action: () -> Void
}

struct TerminalTabs: View {
    @EnvironmentObject var router: MainFlowRouter
    @Binding var selectedTab: TerminalTab
    @Namespace private var tabNamespace

    private var tabItems: [TabItem] {
        [
            TabItem(tab: .merchants, image: "flash", title: "Merchants") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .merchants
                }
            },
            TabItem(tab: .time, image: "notification", title: "Time") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .time
                }
            },
            TabItem(tab: .camel, image: "update_left", title: "Camel") {
                router.pushOldTerminal()
            },
        ]
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabItems, id: \.tab) { item in
                Button {
                    hapticFeedback()
                    item.action()
                } label: {
                    HStack {
                        Image(item.image)
                            .foregroundStyle(textGradient(isSelected: selectedTab == item.tab))

                        Text(item.title)
                            .font(.inter(normalize(11), weight: .semibold))
                            .foregroundStyle(textGradient(isSelected: selectedTab == item.tab))
                    }
                    .padding(.vertical, normalizeHeight(8))
                    .frame(maxWidth: .infinity)
                    .background {
                        if selectedTab == item.tab {
                            RoundedRectangle(cornerRadius: normalize(12))
                                .fill(Color(hex: "031822"))
                                .matchedGeometryEffect(id: "tabBackground", in: tabNamespace)
                        }
                    }
                }
            }
        }
        .padding(.vertical, normalizeHeight(4))
        .padding(.horizontal, normalizeWidth(4))
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color(hex: "000000").opacity(0.2))
        )
    }

    private func textGradient(isSelected: Bool) -> Color {
        isSelected ? Color(hex: "#20FFEA") : .colorTextDark.opacity(0.6)
    }
}

#Preview {
    @Previewable @State var selectedTab: TerminalTab = .merchants
    ZStack {
        Color.colorTabBar
            .ignoresSafeArea()
        TerminalTabs(selectedTab: $selectedTab)
            .padding(.horizontal, normalizeWidth(16))
    }
}
