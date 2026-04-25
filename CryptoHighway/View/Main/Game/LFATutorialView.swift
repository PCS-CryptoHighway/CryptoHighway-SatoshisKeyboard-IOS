//
//  LFATutorialView.swift
//  CryptoHighway
//

import SwiftUI

struct LFATutorialView: View {
    @Environment(\.dismiss) private var dismiss

    // Asset names for the 4 tutorial screenshots — add these to Assets.xcassets
    private let tutorialImages = [
        "lfa_tutorial_1",
        "lfa_tutorial_2",
        "lfa_tutorial_3",
        "lfa_tutorial_4"
    ]

    private let sections: [TutorialSection] = [
        TutorialSection(
            title: "Basics",
            subtitle: "Learn the fundamentals",
            items: [
                TutorialItem(icon: "hand.tap.fill", color: "2DD4A8", title: "Tap", description: "Tap the screen or center button to perform a Normal attack. Each tap adds +1 to your combo."),
                TutorialItem(icon: "hand.draw.fill", color: "3B82F6", title: "Swipe", description: "Swipe anywhere on the screen to perform a Dash attack. Each swipe adds +3 to your combo."),
                TutorialItem(icon: "bolt.fill", color: "F59E0B", title: "Build Combo", description: "Keep tapping and swiping to build your combo multiplier as high as possible.")
            ]
        ),
        TutorialSection(
            title: "Chain Attacks",
            subtitle: "Master the attack chain for maximum damage",
            items: [
                TutorialItem(icon: "bolt.trianglebadge.exclamationmark.fill", color: "F59E0B", title: "Ultimate", description: "After a Normal or Dash, the left button glows for 1.9 seconds. Tap it to unleash an Ultimate attack that consumes your combo."),
                TutorialItem(icon: "scope", color: "8B5CF6", title: "Omegatsu", description: "After an Ultimate, the right button glows for 1.9 seconds. Tap it to enter Omegatsu — a 3.7 second boss phase where every tap counts."),
                TutorialItem(icon: "timer", color: "EF4444", title: "Timing is Key", description: "Chain windows last only 1.9 seconds. If you miss the window, you'll need to start the chain again.")
            ]
        ),
        TutorialSection(
            title: "Special Moves",
            subtitle: "Use special moves to boost your score",
            items: [
                TutorialItem(icon: "bolt.circle.fill", color: "8B5CF6", title: "Onegetsu", description: "Tap the right button during normal play to perform Onegetsu, which adds +10 to your combo instantly."),
                TutorialItem(icon: "star.fill", color: "FFD700", title: "Drops", description: "Completing an Omegatsu phase may reward you with rare drops. Higher combos increase your chances."),
                TutorialItem(icon: "chart.line.uptrend.xyaxis", color: "2DD4A8", title: "Score", description: "Your score is calculated based on your combo, actions, and timing. Aim for the highest score possible!")
            ]
        ),
        TutorialSection(
            title: "The Flow",
            subtitle: "Put it all together",
            items: [
                TutorialItem(icon: "1.circle.fill", color: "2DD4A8", title: "Step 1: Build Combo", description: "Tap and swipe to rack up your combo multiplier."),
                TutorialItem(icon: "2.circle.fill", color: "F59E0B", title: "Step 2: Ultimate", description: "When the left button glows, hit it to unleash Ultimate."),
                TutorialItem(icon: "3.circle.fill", color: "8B5CF6", title: "Step 3: Omegatsu", description: "When the right button glows, hit it to enter Omegatsu boss phase. Tap as fast as you can!"),
                TutorialItem(icon: "4.circle.fill", color: "FFD700", title: "Step 4: Collect", description: "Earn your score and collect any drops. Then start again!")
            ]
        ),
        TutorialSection(
            title: "Drop Rates",
            subtitle: "Omegatsu completion reward probabilities",
            items: [
                TutorialItem(icon: "circle.fill", color: "FFD700", title: "Common — Gold, Scrolls", description: "100% drop rate."),
                TutorialItem(icon: "diamond.fill", color: "3B82F6", title: "Rare — Standard +0 Item", description: "0.09% drop rate."),
                TutorialItem(icon: "star.diamond.fill", color: "8B5CF6", title: "Epic — Any Item at +3", description: "0.009% drop rate."),
                TutorialItem(icon: "crown.fill", color: "EF4444", title: "Legendary — Ancient / Primal Ancient", description: "0.0009% drop rate.")
            ]
        ),
        TutorialSection(
            title: "Quantum Forge",
            subtitle: "Transparent upgrades — there is always a 100% path",
            items: [
                TutorialItem(icon: "percent", color: "2DD4A8", title: "Probability Shown First", description: "The Forge sheet shows the exact success rate before you commit. Costs are fixed per target level — you always know what you're spending."),
                TutorialItem(icon: "checkmark.seal.fill", color: "2DD4A8", title: "Guaranteed Path", description: "Commit max resources — equal-level sacrifice + 5 Boost Scrolls — and the chance becomes 100%. The outcome is deterministic when these conditions are met."),
                TutorialItem(icon: "arrow.up.forward.circle", color: "F59E0B", title: "Grinding Always Works", description: "Every upgrade is reachable through gameplay. Drops, scrolls, and Gold can all be earned by playing — no purchase is required to advance.")
            ]
        ),
        TutorialSection(
            title: "Virtual Only",
            subtitle: "Nothing here converts to real money",
            items: [
                TutorialItem(icon: "lock.fill", color: "94A3B8", title: "P1X is Gameplay-Only", description: "P1X is the primary in-game reward currency. It is earned only by playing (LFA combos, Omegatsu rewards). It cannot be purchased, traded, or exchanged."),
                TutorialItem(icon: "circle.grid.cross.fill", color: "F59E0B", title: "Gold is Virtual Content", description: "Gold can be earned in-game or purchased as virtual content. Used for the Forge and the player marketplace."),
                TutorialItem(icon: "shield.lefthalf.filled", color: "2DD4A8", title: "No Real-World Value", description: "All currencies, items, and levels stay inside the game. None can be exchanged for real money, cryptocurrency, or any real asset.")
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

                // Single scrollable page
                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(24)) {
                        // Tutorial screenshots carousel
                        tutorialImageCarousel

                        // All sections
                        ForEach(sections, id: \.title) { section in
                            sectionView(section)
                        }
                    }
                    .padding(.bottom, normalizeHeight(40))
                }
            }
        }
    }

    // MARK: - Image Carousel

    private var tutorialImageCarousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: normalizeWidth(12)) {
                ForEach(tutorialImages, id: \.self) { imageName in
                    Image(imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: normalizeWidth(260), height: normalizeHeight(460))
                        .clipShape(RoundedRectangle(cornerRadius: normalize(16)))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(16))
                                .strokeBorder(Color.colorTextDark.opacity(0.1), lineWidth: 1)
                        )
                }
            }
            .padding(.horizontal, normalizeWidth(16))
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
