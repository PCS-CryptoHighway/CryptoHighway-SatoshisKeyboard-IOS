//
//  LFATutorialView.swift
//  CryptoHighway
//

import SwiftUI

struct LFATutorialView: View {
    @Environment(\.dismiss) private var dismiss

    // tutorialImages array kaldırıldı — Assets.xcassets'te `lfa_tutorial_1..4`
    // resimleri YOKTU; carousel her açılışta 4 boş frame + console'a "No image
    // named lfa_tutorial_X" warn'u atıyordu. Tutorial zaten 7 sectionlu detaylı
    // anlatımla yeterli; carousel placeholder'sız Apple/Stripe-grade minimalism.

    // Plan §60 PASS 8 (2026-04-27) — Text polish: tüm description'lar
    // kısaltıldı, tekrar/gereksiz uzunluk temizlendi. Tutorial netliği
    // korunur; kelime sayısı yarıya iner. Brand: kısa, mono-friendly.
    private let sections: [TutorialSection] = [
        TutorialSection(
            title: "Basics",
            subtitle: "The fundamentals",
            items: [
                TutorialItem(icon: "hand.tap.fill", color: "2DD4A8", title: "Tap", description: "Tap to attack. +1 combo."),
                TutorialItem(icon: "hand.draw.fill", color: "3B82F6", title: "Swipe", description: "Swipe to dash. +3 combo."),
                TutorialItem(icon: "bolt.fill", color: "F59E0B", title: "Build Combo", description: "Stack combo as high as you can.")
            ]
        ),
        TutorialSection(
            title: "Chain Attacks",
            subtitle: "Master the chain",
            items: [
                TutorialItem(icon: "bolt.trianglebadge.exclamationmark.fill", color: "F59E0B", title: "Ultimate", description: "Left button glows 1.9 s. Tap to fire Ultimate — consumes combo."),
                TutorialItem(icon: "scope", color: "8B5CF6", title: "Omegatsu", description: "Right button glows after Ultimate. Tap to enter the 3.7 s boss phase."),
                TutorialItem(icon: "timer", color: "EF4444", title: "Timing", description: "Windows last 1.9 s. Miss it, restart the chain.")
            ]
        ),
        TutorialSection(
            title: "Special Moves",
            subtitle: "Boost your score",
            items: [
                TutorialItem(icon: "bolt.circle.fill", color: "8B5CF6", title: "Onegetsu", description: "Right tap outside boss phase — instant +10 combo, costs 1M P1X."),
                TutorialItem(icon: "star.fill", color: "FFD700", title: "Drops", description: "Omegatsu can drop rare items. Higher combo = better odds."),
                TutorialItem(icon: "chart.line.uptrend.xyaxis", color: "2DD4A8", title: "Score", description: "Combo + actions + timing.")
            ]
        ),
        TutorialSection(
            title: "The Flow",
            subtitle: "Put it together",
            items: [
                TutorialItem(icon: "1.circle.fill", color: "2DD4A8", title: "Step 1 — Combo", description: "Tap and swipe to stack."),
                TutorialItem(icon: "2.circle.fill", color: "F59E0B", title: "Step 2 — Ultimate", description: "Hit the glowing left button."),
                TutorialItem(icon: "3.circle.fill", color: "8B5CF6", title: "Step 3 — Omegatsu", description: "Right button glows. Tap fast."),
                TutorialItem(icon: "4.circle.fill", color: "FFD700", title: "Step 4 — Collect", description: "Earn score, collect drops, repeat.")
            ]
        ),
        TutorialSection(
            title: "Chain Mechanics",
            subtitle: "Why each chain matters",
            items: [
                TutorialItem(icon: "link", color: "2DD4A8", title: "Each Chain = Attempt", description: "Every Omegatsu = +1 chain. Skip a day, chain resets. Effort accumulates."),
                TutorialItem(icon: "chart.bar.xaxis", color: "F59E0B", title: "Boosts Drop Rates", description: "Streak days × base rate = drop chance. 60 days = 60× rare drops."),
                TutorialItem(icon: "bolt.fill", color: "EF4444", title: "Multiplies Combos", description: "Omegatsu tap gain × streak day count. ×60 at 60-day streak."),
                TutorialItem(icon: "trophy.fill", color: "FBBF24", title: "Climbs Leaderboard", description: "Biological score ranks. Anti-cheat flags >35 APS — those chains don't rank.")
            ]
        ),
        TutorialSection(
            title: "Drop Rates",
            subtitle: "Omegatsu reward odds",
            items: [
                TutorialItem(icon: "circle.fill", color: "FFD700", title: "Common — Gold, Scrolls", description: "100%."),
                TutorialItem(icon: "diamond.fill", color: "3B82F6", title: "Rare — Standard +0", description: "0.09%."),
                TutorialItem(icon: "sparkles", color: "8B5CF6", title: "Epic — Any Item +3", description: "0.009%."),
                TutorialItem(icon: "crown.fill", color: "EF4444", title: "Legendary — Ancient / Primal", description: "0.0009%.")
            ]
        ),
        TutorialSection(
            title: "Quantum Forge",
            subtitle: "There is always a 100% path",
            items: [
                TutorialItem(icon: "percent", color: "2DD4A8", title: "Probability First", description: "Forge shows the exact rate before you commit. Cost fixed per level."),
                TutorialItem(icon: "checkmark.seal.fill", color: "2DD4A8", title: "Guaranteed Path", description: "Equal-level sacrifice + 5 Boost Scrolls = 100%."),
                TutorialItem(icon: "arrow.up.forward.circle", color: "F59E0B", title: "Grinding Works", description: "Every upgrade reachable through gameplay. No purchase required.")
            ]
        ),
        TutorialSection(
            title: "Virtual Only",
            subtitle: "Nothing converts to real money",
            items: [
                TutorialItem(icon: "lock.fill", color: "94A3B8", title: "P1X is Gameplay-Only", description: "Earned only by playing. Cannot be purchased, traded, or exchanged."),
                TutorialItem(icon: "circle.grid.cross.fill", color: "F59E0B", title: "Gold is Virtual", description: "Earnable or purchasable. Used for Forge and marketplace."),
                TutorialItem(icon: "shield.lefthalf.filled", color: "2DD4A8", title: "No Real-World Value", description: "All currencies and items stay inside the game.")
            ]
        )
    ]

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("How to Play")
                        .font(.dmSans(normalize(22), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: normalize(24)))
                            .foregroundStyle(.colorTextDark.opacity(0.5))
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(8))

                // Single scrollable page (carousel kaldırıldı — asset yoktu)
                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(24)) {
                        // All sections — direct go to content, no broken hero
                        ForEach(sections, id: \.title) { section in
                            sectionView(section)
                        }
                    }
                    .padding(.top, normalizeHeight(8))
                    .padding(.bottom, normalizeHeight(40))
                }
            }
        }
    }

    // MARK: - Section View

    private func sectionView(_ section: TutorialSection) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(section.title)
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Text(section.subtitle)
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
            }

            ForEach(section.items, id: \.title) { item in
                tutorialItemRow(item)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - Item Row

    private func tutorialItemRow(_ item: TutorialItem) -> some View {
        HStack(alignment: .top, spacing: normalizeWidth(14)) {
            ZStack {
                Circle()
                    .fill(Color(hex: item.color).opacity(0.15))
                    .frame(width: normalizeWidth(44), height: normalizeWidth(44))
                Image(systemName: item.icon)
                    .font(.system(size: normalize(20), weight: .semibold))
                    .foregroundStyle(Color(hex: item.color))
            }

            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(item.title)
                    .font(.inter(normalize(15), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Text(item.description)
                    .font(.inter(normalize(13), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.65))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(normalize(14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(Color.colorBackgroundDark.opacity(0.4))
        )
    }
}

// MARK: - Models

private struct TutorialSection {
    let title: String
    let subtitle: String
    let items: [TutorialItem]
}

private struct TutorialItem {
    let icon: String
    let color: String
    let title: String
    let description: String
}

#Preview {
    LFATutorialView()
}
