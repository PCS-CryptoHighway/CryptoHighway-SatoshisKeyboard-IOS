//
//  TerminalTabs.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

enum TerminalTab: String, CaseIterable {
    case caravan = "Caravan"
    case signal = "Signal"
    case item = "Item"
    case crypto = "Crypto"
}

enum CaravanTab: String, CaseIterable {
    case premium = "Premium"
    case gold = "Gold"
    case usd = "USD"
    case items = "Items"
}

struct TabItem<Tab: Hashable> {
    let tab: Tab
    let title: String
    let action: () -> Void
}

struct TerminalTabs: View {
    @EnvironmentObject var router: MainFlowRouter
    @Binding var selectedTab: TerminalTab
    @Namespace private var tabNamespace

    private var tabItems: [TabItem<TerminalTab>] {
        [
            TabItem(tab: .caravan, title: "Caravan") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .caravan
                }
            },
            TabItem(tab: .signal, title: "Signal") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .signal
                }
            },
            TabItem(tab: .item, title: "Item") {
//                router.pushOldTerminal()
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .item
                }
            },
            TabItem(tab: .crypto, title: "Crypto") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .crypto
                }
            }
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
                .fill(.colorBlack.opacity(0.2))
        )
    }

    private func textGradient(isSelected: Bool) -> LinearGradient {
        isSelected ? LinearGradient(colors: [.brand, Color(hex: "B5E3A3")], startPoint: .leading, endPoint: .trailing) : LinearGradient(colors: [.colorTextDark.opacity(0.6)], startPoint: .leading, endPoint: .trailing)
    }
}

struct CaravanTabs: View {
    @Binding var selectedTab: CaravanTab
    @Namespace private var tabNamespace

    private var tabItems: [TabItem<CaravanTab>] {
        [
            TabItem(tab: .premium, title: "Premium") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .premium
                }
            },
            TabItem(tab: .gold, title: "Gold") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .gold
                }
            },
            TabItem(tab: .usd, title: "USD") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .usd
                }
            },
            TabItem(tab: .items, title: "Items"){
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)){
                    selectedTab = .items
                }
            }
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
                .fill(.colorBlack.opacity(0.2))
        )
    }

    private func textGradient(isSelected: Bool) -> Color {
        isSelected ? .brand : .colorTextDark.opacity(0.6)
    }
}

struct ProTabs: View {
    @Binding var selectedTab: TerminalTab
    @Namespace private var tabNamespace

    private var tabItems: [TabItem<TerminalTab>] {
        [
            TabItem(tab: .caravan, title: "Caravan") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .caravan
                }
            },
            TabItem(tab: .signal, title: "Signal") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .signal
                }
            },
            TabItem(tab: .item, title: "Item") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .item
                }
            },
            TabItem(tab: .crypto, title: "Crypto") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .crypto
                }
            }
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
                .fill(.colorBlack.opacity(0.2))
        )
    }

    private func textGradient(isSelected: Bool) -> Color {
        isSelected ? .brand : .colorTextDark.opacity(0.6)
    }
}

#Preview {
    @Previewable @State var selectedTab: TerminalTab = .crypto
    ZStack {
        Color.colorTabBar
            .ignoresSafeArea()
        TerminalTabs(selectedTab: $selectedTab)
            .padding(.horizontal, normalizeWidth(16))
    }
}
