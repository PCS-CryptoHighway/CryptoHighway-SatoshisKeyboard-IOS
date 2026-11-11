//
//  TerminalTabs.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

/// Full-width tab bar'ların (TerminalTabs/CaravanTabs/ProTabs) ortak seçili-pill
/// zemini — DoctrineSegmentedControl ile aynı Ryu dili: doktrin-accent gradient
/// dolgu + kenarlık + yumuşak glow. Kuşanılan doktrinin rengine bürünür; yoksa
/// brand teal. matchedGeometry çağıran tarafta uygulanır.
struct DoctrineSelectedTabBackground: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var accent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? Color.rdlVurgu }
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [accent.opacity(0.26), accent.opacity(0.11)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
            RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                .strokeBorder(accent.opacity(0.5), lineWidth: 1)
        }
        .shadow(color: accent.opacity(0.28), radius: normalize(6), y: 0)
    }
}

/// Full-width tab bar'larda seçili/pasif metin rengi — doktrin-accent reaktif.
private struct DoctrineTabAccent {
    static func color(worn: String, isSelected: Bool) -> Color {
        let accent = IdentitySet(rawValue: worn)?.accent ?? Color.rdlVurgu
        return isSelected ? accent : .rdlSoluk
    }
}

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
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""

    // LFA-only launch: Signal (Streak) tab gizli — mission content crypto symbol leak riski.
    private let showSignalTab = false

    private var tabItems: [TabItem<TerminalTab>] {
        var items: [TabItem<TerminalTab>] = [
            TabItem(tab: .store, title: "Store") {
                withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.65))) {
                    selectedTab = .store
                }
            },
            TabItem(tab: .item, title: AppLocale.t("terminal.tab.item")) {
                withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.65))) {
                    selectedTab = .item
                }
            }
        ]
        if showSignalTab {
            items.append(TabItem(tab: .signal, title: "Streak") {
                withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.65))) {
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
                            DoctrineSelectedTabBackground()
                                .matchedGeometryEffect(id: "tabBackground", in: tabNamespace)
                        }
                    }
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · sekme segmenti — ikincil
            }
        }
        .padding(.vertical, normalizeHeight(4))
        .padding(.horizontal, normalizeWidth(4))
        .frame(maxWidth: .infinity)
        // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · hüküm 21.222 · sınıf turu)
        //    Dolgu ZATEN `Color.kartZemini` idi, elle yazılmış hâli. Kanonu
        //    KOPYALAYAN kod kanonu ÇAĞIRMIYORSA kanondan yararlanamaz:
        //    dövülmüş bizote bu yüzeye HİÇ ulaşmıyordu.
        .cardStyle(cornerRadius: normalize(16))
    }

    private func textGradient(isSelected: Bool) -> Color {
        DoctrineTabAccent.color(worn: wornRaw, isSelected: isSelected)
    }
}

struct CaravanTabs: View {
    @Binding var selectedTab: CaravanTab
    @Namespace private var tabNamespace
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""

    private var tabItems: [TabItem<CaravanTab>] {
        [
            TabItem(tab: .premium, title: AppLocale.t("terminal.tab.premium")) {
                withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.65))) {
                    selectedTab = .premium
                }
            },
            TabItem(tab: .gold, title: AppLocale.t("terminal.tab.gold")) {
                withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.65))) {
                    selectedTab = .gold
                }
            },
            // dalga-8 (h.34): sekme etiketi "$" (P1X adı oyuncuya görünmez).
            TabItem(tab: .usd, title: P1XSymbol.isaret) {
                withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.65))) {
                    selectedTab = .usd
                }
            }
            // "Items" sekmesi GİZLENDİ (inceleme kararı #2, build 232 —
            // a5b1ad2 emsali: AÇILMAMIŞ sistem yüzey/sekme olamaz). Sekme
            // "Coming Soon" perdesine açılıyordu = kalıcı ölü kapı. Gold
            // Auction House açıldığında TabItem(tab: .items, title: "Items")
            // buraya geri eklenir; case + içerik ekranı yerinde duruyor.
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
                            DoctrineSelectedTabBackground()
                                .matchedGeometryEffect(id: "tabBackground", in: tabNamespace)
                        }
                    }
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · sekme segmenti — ikincil
            }
        }
        .padding(.vertical, normalizeHeight(4))
        .padding(.horizontal, normalizeWidth(4))
        .frame(maxWidth: .infinity)
        // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · hüküm 21.222 · sınıf turu)
        //    Dolgu ZATEN `Color.kartZemini` idi, elle yazılmış hâli. Kanonu
        //    KOPYALAYAN kod kanonu ÇAĞIRMIYORSA kanondan yararlanamaz:
        //    dövülmüş bizote bu yüzeye HİÇ ulaşmıyordu.
        .cardStyle(cornerRadius: normalize(16))
    }

    private func textGradient(isSelected: Bool) -> Color {
        DoctrineTabAccent.color(worn: wornRaw, isSelected: isSelected)
    }
}

struct ProTabs: View {
    @Binding var selectedTab: TerminalTab
    @Namespace private var tabNamespace
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""

    private var tabItems: [TabItem<TerminalTab>] {
        [
            TabItem(tab: .item, title: AppLocale.t("terminal.tab.item")) {
                withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.65))) {
                    selectedTab = .item
                }
            },
            TabItem(tab: .signal, title: "Crypto") {
                withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.65))) {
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
                            DoctrineSelectedTabBackground()
                                .matchedGeometryEffect(id: "tabBackground", in: tabNamespace)
                        }
                    }
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · sekme segmenti — ikincil
            }
        }
        .padding(.vertical, normalizeHeight(4))
        .padding(.horizontal, normalizeWidth(4))
        .frame(maxWidth: .infinity)
        // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · hüküm 21.222 · sınıf turu)
        //    Dolgu ZATEN `Color.kartZemini` idi, elle yazılmış hâli. Kanonu
        //    KOPYALAYAN kod kanonu ÇAĞIRMIYORSA kanondan yararlanamaz:
        //    dövülmüş bizote bu yüzeye HİÇ ulaşmıyordu.
        .cardStyle(cornerRadius: normalize(16))
    }

    private func textGradient(isSelected: Bool) -> Color {
        DoctrineTabAccent.color(worn: wornRaw, isSelected: isSelected)
    }
}

#Preview {
    @Previewable @State var selectedTab: TerminalTab = .store
    ZStack {
        Color.rdlZemin
            .ignoresSafeArea()
        TerminalTabs(selectedTab: $selectedTab)
            .padding(.horizontal, normalizeWidth(16))
    }
}
