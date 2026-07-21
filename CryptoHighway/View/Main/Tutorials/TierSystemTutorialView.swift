//
//  TierSystemTutorialView.swift
//  CryptoHighway
//
//  Equipment & Tier system tutorial. Standard / Paragon / Ancient /
//  Primal Ancient — internal level encoding + display rules + tier
//  promotion mechanics.
//
//  Plan §29 — onboarding gap: a fresh player sees "Ancient +1
//  Keyboard" and "Paragon Keyboard" without context. This page makes
//  the progression mental model explicit.
//

import SwiftUI

struct TierSystemTutorialView: View {
    @Environment(\.dismiss) private var dismiss

    private let tiers: [TierExample] = [
        TierExample(
            name: "Standard",
            range: "+0 to +9",
            color: "94A3B8",
            backgroundColor: "1F2937",
            description: "Starting tier. 100% upgrade chance, no sacrifice required, low cost. The most accessible upgrades.",
            example: "Keyboard +0 → Keyboard +9"
        ),
        TierExample(
            name: "Paragon",
            range: "+0 to +999",
            color: "60A5FA",
            backgroundColor: "1E3A5F",
            description: "First serious tier. Starts at 99% chance, decays gradually. Sacrifice required (tier-floor or same-level).",
            example: "Paragon Keyboard → Paragon +5 Keyboard"
        ),
        TierExample(
            name: "Ancient",
            range: "+0 to +9999",
            color: "FB923C",
            backgroundColor: "3D1F00",
            description: "High-end tier. Fixed 25% base chance — equal-level sacrifice + 5 Boost Scrolls = 100% guaranteed.",
            example: "Ancient Keyboard → Ancient +1 Keyboard"
        ),
        TierExample(
            name: "Primal Ancient",
            range: "MAX",
            color: "F87171",
            backgroundColor: "3B0000",
            description: "Absolute cap. Cannot be refined further. The crown jewel of an item line.",
            example: "Primal Ancient Keyboard"
        ),
    ]

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        heroBlock
                        tiersList
                        promotionRules
                    }
                    .padding(.bottom, normalizeHeight(40))
                }
            }
        }
    }

    private var header: some View {
        HStack {
            Text("Tier System")
                .font(.dmSans(normalize(22), weight: .bold))
                .foregroundStyle(.colorTextDark)
            Spacer()
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: normalize(24)))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(8))
    }

    private var heroBlock: some View {
        VStack(spacing: normalizeHeight(10)) {
            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: normalize(60), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.brandBlue, Color(hex: "F87171")],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .padding(.top, normalizeHeight(12))

            Text("Four tiers. One progression.")
                .font(.inter(normalize(17), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text("Every refineable item climbs the same ladder. Forge moves you one rung at a time.")
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(28))
        }
    }

    private var tiersList: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text("THE LADDER")
                .font(.inter(normalize(10), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1.5)
                .padding(.horizontal, normalizeWidth(16))

            ForEach(tiers, id: \.name) { tier in
                tierCard(tier)
                    .padding(.horizontal, normalizeWidth(16))
            }
        }
    }

    private func tierCard(_ tier: TierExample) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(10)) {
                ZStack {
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(Color(hex: tier.color).opacity(0.18))
                        .frame(width: normalize(48), height: normalize(48))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .stroke(Color(hex: tier.color), lineWidth: 2)
                        )
                    Text(tier.name.prefix(1))
                        .font(.dmSans(normalize(22), weight: .black))
                        .foregroundStyle(Color(hex: tier.color))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(tier.name)
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(Color(hex: tier.color))
                    Text(tier.range)
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.55))
                        .tracking(0.5)
                }
                Spacer()
            }

            Text(tier.description)
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 6) {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: normalize(11)))
                    .foregroundStyle(Color(hex: tier.color).opacity(0.7))
                Text(tier.example)
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
            }
        }
        .padding(normalize(14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(Color(hex: tier.backgroundColor).opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(14))
                        .stroke(Color(hex: tier.color).opacity(0.25), lineWidth: 1)
                )
        )
    }

    private var promotionRules: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text("PROMOTION RULES")
                .font(.inter(normalize(10), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1.5)

            ruleRow(
                icon: "arrow.up.right.circle.fill",
                color: "F97316",
                title: "Standard +9 → Paragon +0",
                desc: "Special transition. Real sacrifice required (Copy Scroll forbidden here)."
            )
            ruleRow(
                icon: "arrow.up.right.circle.fill",
                color: "FB923C",
                title: "Paragon +999 → Ancient +0",
                desc: "Natural climb. Tier-floor sacrifice OR same-level (+50% bonus)."
            )
            ruleRow(
                icon: "arrow.up.right.circle.fill",
                color: "F87171",
                title: "Ancient +9999 → Primal Ancient",
                desc: "Final ascent. Same sacrifice rules; cap reached at Primal."
            )
            ruleRow(
                icon: "lock.fill",
                color: "94A3B8",
                title: "Primal Ancient",
                desc: "MAX. The Forge displays a closure card; no further refinement attempts."
            )
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    private func ruleRow(icon: String, color: String, title: String, desc: String) -> some View {
        HStack(alignment: .top, spacing: normalizeWidth(12)) {
            Image(systemName: icon)
                .font(.system(size: normalize(16), weight: .semibold))
                .foregroundStyle(Color(hex: color))
                .frame(width: normalize(28))
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.inter(normalize(13), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Text(desc)
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(normalize(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.colorBackgroundDark.opacity(0.4))
        )
    }
}

private struct TierExample {
    let name: String
    let range: String
    let color: String
    let backgroundColor: String
    let description: String
    let example: String
}

#Preview { TierSystemTutorialView() }
