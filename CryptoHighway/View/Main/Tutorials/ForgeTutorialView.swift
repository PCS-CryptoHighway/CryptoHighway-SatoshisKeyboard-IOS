//
//  ForgeTutorialView.swift
//  CryptoHighway
//
//  Dedicated Quantum Forge tutorial. Reachable from TutorialHubView.
//  Apple gambling defense (plan §26 + §35) — explains the deterministic
//  100% guaranteed path BEFORE the player commits resources.
//

import SwiftUI

struct ForgeTutorialView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        heroBlock
                        sectionView(title: "Cost Formula", subtitle: "Always known up-front", items: [
                            // PARA İŞARETİ (P1XSymbol.swift) — "P1X cost"
                            // satırının ikonu dollarsign.circle.fill idi:
                            // gerçek para YOK, dolar glifi de olmamalı.
                            // x.circle.fill = P1X'in kendi harfi.
                            ("x.circle.fill", "2DD4A8", "P1X cost", "Target level × 1,000,000,000 P1X. Earned only by playing."),
                            ("circle.grid.cross.fill", "FFD700", "Gold cost", "Target level Gold. Earnable in-game OR as a virtual pack."),
                        ])
                        sectionView(title: "Success Rate", subtitle: "Probability shown before commit", items: [
                            ("percent", "60A5FA", "Base chance", "Standard +0..+9 = 100%. Paragon +0 = 99%, decays to 25% floor."),
                            ("checkmark.seal.fill", "2DD4A8", "Equal-level sacrifice", "+50% bonus when sacrificing the same level (Paragon+ targets)."),
                            ("scroll.fill", "F59E0B", "Boost Scrolls", "+5% per scroll, max 5 scrolls = +25%."),
                        ])
                        sectionView(title: "Guaranteed Path", subtitle: "100% achievable with max resources", items: [
                            ("crown.fill", "EF4444", "Equal sacrifice + 5 boosts", "Even at 25% base floor, the math reaches 100%. The roll is deterministic."),
                            ("arrow.up.circle.fill", "F97316", "Tier promotions", "Standard +9 → Paragon +0 requires a real sacrifice (Copy Scroll forbidden)."),
                            ("lock.fill", "94A3B8", "RefineMaster gate", "Required level ≥ target's current level. Earn from Omegatsu drops."),
                        ])
                        sectionView(title: "Failure Behavior", subtitle: "What happens if the roll misses", items: [
                            ("flame.fill", "F97316", "Materials burned", "Sacrifice + Boost Scrolls consumed."),
                            ("shield.fill", "2DD4A8", "Item preserved", "Target item stays at current level — no level drop."),
                            ("arrow.clockwise", "60A5FA", "Try again", "Resources renewable through gameplay; 100% path always reachable."),
                        ])
                        sectionView(title: "Compliance", subtitle: "Apple gambling defense", items: [
                            ("eye.fill", "60A5FA", "Probability transparent", "Effective rate shown BEFORE you tap Forge."),
                            ("checkmark.shield.fill", "2DD4A8", "Determinism present", "Max-resource path is mathematically 100%, not RNG."),
                            ("doc.text.fill", "94A3B8", "17+ rating + flag", "Simulated Gambling flagged in App Store with disclosure."),
                        ])
                    }
                    .padding(.bottom, normalizeHeight(40))
                }
            }
        }
    }

    private var header: some View {
        HStack {
            Text("Quantum Forge")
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
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "sparkles")
                .font(.system(size: normalize(60), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.tierAncient, Color.brandGold],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .padding(.top, normalizeHeight(12))

            Text("Upgrade with confidence")
                .font(.inter(normalize(18), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text("No surprise outcomes. Probabilities are shown before you commit. A 100% guaranteed path is always reachable through gameplay.")
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(28))
        }
    }

    private func sectionView(title: String, subtitle: String, items: [(String, String, String, String)]) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.inter(normalize(18), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Text(subtitle)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
            }

            ForEach(items, id: \.2) { item in
                tutorialRow(icon: item.0, color: item.1, title: item.2, desc: item.3)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    private func tutorialRow(icon: String, color: String, title: String, desc: String) -> some View {
        HStack(alignment: .top, spacing: normalizeWidth(14)) {
            ZStack {
                Circle()
                    .fill(Color(hex: color).opacity(0.15))
                    .frame(width: normalize(40), height: normalize(40))
                Image(systemName: icon)
                    .font(.system(size: normalize(18), weight: .semibold))
                    .foregroundStyle(Color(hex: color))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Text(desc)
                    .font(.inter(normalize(12), weight: .regular))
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

#Preview { ForgeTutorialView() }
