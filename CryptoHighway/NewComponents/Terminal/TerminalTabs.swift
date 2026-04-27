//
//  TerminalTabs.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

enum TerminalTab: String, CaseIterable {
    case store = "Store"
    case item = "Item"
    case signal = "Streak"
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

    // LFA-only launch: Signal (Streak) tab gizli — mission content crypto symbol leak riski.
    private let showSignalTab = false

    private var tabItems: [TabItem<TerminalTab>] {
        var items: [TabItem<TerminalTab>] = [
            TabItem(tab: .store, title: "Store") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .store
                }
            },
            TabItem(tab: .item, title: "Item") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .item
                }
            }
        ]
        if showSignalTab {
            items.append(TabItem(tab: .signal, title: "Streak") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .signal
                }
            })
        }
        return items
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
            TabItem(tab: .usd, title: "P1X") {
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
            TabItem(tab: .item, title: "Item") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .item
                }
            },
            TabItem(tab: .signal, title: "Crypto") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                    selectedTab = .signal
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
    @Previewable @State var selectedTab: TerminalTab = .store
    ZStack {
        Color.colorTabBar
            .ignoresSafeArea()
        TerminalTabs(selectedTab: $selectedTab)
            .padding(.horizontal, normalizeWidth(16))
    }
}
