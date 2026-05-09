//
//  CustomTabBar.swift
//  CryptoHighway
//
//  Maximinimalist Main-Navigator Bar
//  ----------------------------------
//  Native TabView'in tab bar'ı yerine geçer (MainTabView'da
//  `.toolbar(.hidden, for: .tabBar)` ile gizlenir, bu bar VStack alt'ta
//  yerleştirilir). Apple HIG accessibility/badge/dynamic-type davranışları
//  parent NavigationStack'lerden korunur.
//
//  Tab yapısı: LFA (.streak) | Terminal (.main) | Pro (.pro)
//  showStreakTab / showProTab flag'ları MainTabView'dan geçirilir.
//
//  A+B Maximinimalist visual:
//    A. Tab tap → micro glow halo + scale-pop 1.0→1.10→1.0 (microPop) +
//       quickFade renk geçişi + selectionChange haptic
//    B. Çift tık → tab altında 2pt hairline sweep (medExit) + Pro coin
//       mini-label (BTC/ETH/SOL) microPop + medium haptic + .combo SFX
//

import SwiftUI

private let defaultTabAccent = Color.brandTunes400

struct NewCustomTabBar: View {
    @Binding var selectedTab: BottomTab

    /// Per-tab dynamic tint (parent decides: Pro coin renk / Terminal mode
    /// renk / brand cyan). Selected tab bu rengi alır; unselected tabs
    /// `colorTextDark`'ta kalır.
    let accentColor: Color

    /// LFA tab badge (streakAtRisk → "!"). nil ise badge gösterilmez.
    var lfaBadge: String? = nil

    /// Pro coin sub-label (double-tap'te BTC → ETH → SOL cycle değişir).
    /// Boş string ise label gösterilmez.
    var proCoinLabel: String = ""

    /// Tab visibility flags — MainTabView'dan geçer.
    var showStreakTab: Bool = true
    var showProTab: Bool = true

    /// Tab tap callbacks — single tap (selection) ve double-tap (depth) ayrı.
    var onTap: (BottomTab) -> Void

    /// Double-tap pulse counter — her tab için ayrı. Parent her çift tık'ta
    /// bu counter'ı arttırır; TabBarItem onChange ile hairline sweep'i
    /// tetikler.
    var lfaDoubleTapPulse: Int = 0
    var terminalDoubleTapPulse: Int = 0
    var proDoubleTapPulse: Int = 0

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.colorTextDark.opacity(0.05))
                .padding(.bottom, normalizeHeight(10))

            HStack(spacing: 0) {
                if showStreakTab {
                    TabBarItem(
                        icon: "scope",
                        title: "LFA",
                        isSystemImage: true,
                        isSelected: selectedTab == .streak,
                        accentColor: accentColor,
                        badge: lfaBadge,
                        subLabel: "",
                        doubleTapPulseTrigger: lfaDoubleTapPulse,
                        onTap: { onTap(.streak) }
                    )
                }

                TabBarItem(
                    icon: "arrow.up.arrow.down",
                    title: "Terminal",
                    isSystemImage: true,
                    isSelected: selectedTab == .main,
                    accentColor: accentColor,
                    badge: nil,
                    subLabel: "",
                    doubleTapPulseTrigger: terminalDoubleTapPulse,
                    onTap: { onTap(.main) }
                )

                if showProTab {
                    TabBarItem(
                        icon: "chart.line.uptrend.xyaxis",
                        title: "Pro",
                        isSystemImage: true,
                        isSelected: selectedTab == .pro,
                        accentColor: accentColor,
                        badge: nil,
                        subLabel: selectedTab == .pro ? proCoinLabel : "",
                        doubleTapPulseTrigger: proDoubleTapPulse,
                        onTap: { onTap(.pro) }
                    )
                }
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
    let accentColor: Color
    let badge: String?
    let subLabel: String
    let doubleTapPulseTrigger: Int
    let onTap: () -> Void

    @State private var bounceCounter = 0
    @State private var iconScale: CGFloat = 1.0
    @State private var sweepProgress: CGFloat = -0.2
    @State private var subLabelOpacity: Double = 0
    @State private var lastSubLabel: String = ""

    // Maximinimalist badge: entrance scale-pop + soft sustained pulse +
    // red microGlow halo. Sustained warning (streakAtRisk gibi) için repeat
    // pulse haklı — dikkat çekmek için tek istisna. Pulse range 0.85↔1.0
    // ile gürültü düşük, "yaşıyor" sinyali yeterli.
    @State private var badgeScale: CGFloat = 0.6
    @State private var badgePulse: Double = 0.85

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: normalizeHeight(6)) {
                ZStack {
                    // Maximinimalist micro glow halo — sadece selected'da
                    // görünür, quickFade ile yumuşakça açılır/kapanır.
                    Circle()
                        .fill(accentColor)
                        .frame(width: normalizeWidth(28), height: normalizeWidth(28))
                        .blur(radius: 6)
                        .opacity(isSelected ? Glow.micro.opacity : 0)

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
                                isSelected ? accentColor : .colorTextDark
                            )
                            .overlay(alignment: .topTrailing) {
                                if let badge = badge {
                                    ZStack {
                                        // Maximinimalist badge halo — soft red
                                        // microGlow, badge'in dikkatini taşır.
                                        Circle()
                                            .fill(Color.colorError)
                                            .frame(
                                                width: normalize(18),
                                                height: normalize(18)
                                            )
                                            .blur(radius: 4)
                                            .opacity(0.5 * badgePulse)

                                        Text(badge)
                                            .font(.system(size: normalize(8), weight: .bold))
                                            .foregroundStyle(.white)
                                            .padding(.horizontal, 4)
                                            .padding(.vertical, 1)
                                            .background(
                                                Capsule().fill(Color.colorError)
                                            )
                                    }
                                    .scaleEffect(badgeScale)
                                    .opacity(badgePulse)
                                    .offset(x: 6, y: -4)
                                    .onAppear {
                                        withAnimation(Anim.popSpring) {
                                            badgeScale = 1.0
                                        }
                                        withAnimation(
                                            .easeInOut(duration: 1.5)
                                                .repeatForever(autoreverses: true)
                                        ) {
                                            badgePulse = 1.0
                                        }
                                    }
                                }
                            }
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
                                isSelected ? accentColor : .colorTextDark
                            )
                    }
                }
                .scaleEffect(iconScale)

                Text(title)
                    .font(.inter(11, weight: .medium))
                    .foregroundStyle(
                        isSelected ? accentColor : .colorTextDark
                    )

                // Maximinimalist Pro coin sub-label — double-tap cycle'da
                // değişir, microPop ile fade in/out. subLabel boş ise
                // alan kaplamaz.
                if !subLabel.isEmpty {
                    Text(subLabel)
                        .font(.inter(9, weight: .semibold))
                        .tracking(1.2)
                        .foregroundStyle(accentColor.opacity(0.85))
                        .opacity(subLabelOpacity)
                }
            }
            .frame(maxWidth: .infinity)
            .overlay(alignment: .bottom) {
                // Maximinimalist double-tap hairline sweep — soldan sağa
                // 2pt çizgi geçer, tab-aware accentColor. Repeat yok.
                GeometryReader { geo in
                    Rectangle()
                        .fill(
                            LinearGradient(
                                stops: [
                                    .init(color: .clear, location: max(0, sweepProgress - 0.15)),
                                    .init(color: accentColor, location: sweepProgress),
                                    .init(color: .clear, location: min(1, sweepProgress + 0.15))
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width, height: 2)
                        .opacity(sweepProgress >= 0 && sweepProgress <= 1 ? 1 : 0)
                }
                .frame(height: 2)
                .offset(y: 4)
                .allowsHitTesting(false)
            }
            // Maximinimalist quickFade: instant color flip yerine 0.18s
            // yumuşak akış. Glow halo opacity de aynı modifier ile yumuşak.
            .animation(Anim.quickFade, value: isSelected)
            .animation(Anim.quickFade, value: accentColor)
        }
        .buttonStyle(.plain)
        .onChange(of: isSelected) { _, newValue in
            if newValue {
                bounceCounter += 1
                // Maximinimalist scale-pop: SF Symbol bounce'in üstüne ek
                // katman. microPop ile 1.0 → 1.10 → 1.0
                withAnimation(Anim.microPop) { iconScale = 1.10 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                    withAnimation(Anim.microPop) { iconScale = 1.0 }
                }
            }
        }
        .onChange(of: doubleTapPulseTrigger) { _, _ in
            // Hairline sweep — soldan sağa medExit
            sweepProgress = -0.2
            withAnimation(.linear(duration: 0.32)) {
                sweepProgress = 1.2
            }
        }
        .onChange(of: subLabel) { _, newValue in
            // Pro coin label değişti — microPop ile fade in
            guard !newValue.isEmpty, newValue != lastSubLabel else {
                lastSubLabel = newValue
                return
            }
            withAnimation(Anim.microPop) { subLabelOpacity = 1 }
            lastSubLabel = newValue
        }
        .onAppear {
            // İlk render'da subLabel görünür ise opacity tam
            if !subLabel.isEmpty { subLabelOpacity = 1 }
            lastSubLabel = subLabel
        }
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        Color.colorTabBar
            .ignoresSafeArea()

        NewCustomTabBar(
            selectedTab: .constant(.pro),
            accentColor: Color(hex: "F7931A"),
            lfaBadge: "!",
            proCoinLabel: "BTC",
            onTap: { _ in }
        )
    }
}
