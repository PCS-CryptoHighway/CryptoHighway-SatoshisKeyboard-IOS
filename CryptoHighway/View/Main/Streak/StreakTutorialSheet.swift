//
//  StreakTutorialSheet.swift
//  CryptoHighway
//
//  Streak sistemi detaylı tutorial — "kısa, öz, faydalı".
//  Apple/Stripe/Linear language: hairline borders, generous whitespace,
//  monospaced numerics, tier-accent dots, scannable section headers.
//

import SwiftUI

struct StreakTutorialSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(28)) {
                header

                // Core mechanic — what is streak?
                section(
                    title: "Streak",
                    bullets: [
                        ("•", "Complete 1 Chain (Omegatsu) per day → streak +1"),
                        ("•", "Miss a day → streak resets to 1"),
                        ("•", "Day boundary: 00:00 UTC"),
                        ("•", "Longest streak ever is preserved"),
                    ]
                )

                // Chain accumulation
                section(
                    title: "Chains",
                    bullets: [
                        ("•", "Each Omegatsu completion = 1 Chain"),
                        ("•", "Chains accumulate while streak is alive"),
                        ("•", "Streak breaks → chain counter resets to 1"),
                        ("•", "Best chain count ever is preserved"),
                    ]
                )

                // Drop multiplier mechanic
                section(
                    title: "Drop Multiplier",
                    bullets: [
                        ("→", "Streak amplifies combo gain DURING Omegatsu phase"),
                        ("=", "per-tap combo: base × 10 × streakDays"),
                        ("=", "higher streak → faster combo accumulation in 3.7s"),
                        ("=", "more combo locked → better tier roll chance"),
                        ("⚙", "stacked = comboMul × streakMul (Drop Rate Analysis card)"),
                    ]
                )

                // Daily reward
                section(
                    title: "Daily Reward",
                    bullets: [
                        ("→", "First chain of the day grants P1X bonus"),
                        ("=", "reward = streakDays × 1,000 P1X"),
                        ("=", "streak 10 → +10K P1X / day"),
                        ("=", "streak 100 → +100K P1X / day"),
                        ("⚙", "Same-day repeat chains do NOT re-grant"),
                    ]
                )

                // Effort tracking
                section(
                    title: "Effort (APS MR)",
                    bullets: [
                        ("•", "Tracks your all-time peak APS"),
                        ("•", "Updated each Omegatsu completion"),
                        ("•", "Biological speed cap: 35 APS"),
                    ]
                )

                // Streak frames
                section(
                    title: "Streak Frames",
                    bullets: [
                        ("◦", "Bronze   — Day 1+"),
                        ("◦", "Silver   — Day 316+"),
                        ("◦", "Gold     — Day 640+"),
                        ("◦", "Diamond  — Day 1000+"),
                    ]
                )

                // Anti-cheat
                section(
                    title: "Anti-Cheat",
                    bullets: [
                        ("⚠", "APS > 35 flags account → no streak/leaderboard"),
                        ("⚠", "Sustained flatline pattern flags account"),
                        ("⚙", "Drop still rewards; only ranking is paused"),
                    ]
                )

                // Tips
                section(
                    title: "Tips",
                    bullets: [
                        ("✦", "1 chain/day is enough to keep streak alive"),
                        ("✦", "Higher streak → bigger drop pool every chain"),
                        ("✦", "Daily P1X compounds — early start pays off"),
                    ]
                )

                Color.clear.frame(height: normalizeHeight(40))
            }
            .padding(.horizontal, normalizeWidth(24))
            .padding(.top, normalizeHeight(8))
        }
        .background(Color(hex: "0A1128").ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .presentationDetents([.large])
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Circle()
                    .fill(Color(hex: "2DD4A8"))
                    .frame(width: normalize(6), height: normalize(6))
                Text("STREAK SYSTEM")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(Color(hex: "2DD4A8"))
                    .tracking(2.5)
            }

            Text("How daily focus stacks")
                .font(.inter(normalize(22), weight: .black))
                .foregroundStyle(.colorTextDark)

            Text("One chain a day. Each day stacks your drop pool.")
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.55))
                .lineSpacing(3)
                .padding(.top, normalizeHeight(2))
        }
        .padding(.top, normalizeHeight(12))
    }

    // MARK: - Section

    private func section(title: String, bullets: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            Text(title.uppercased())
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.5))
                .tracking(2)

            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                ForEach(bullets.indices, id: \.self) { idx in
                    let (marker, text) = bullets[idx]
                    HStack(alignment: .top, spacing: normalizeWidth(10)) {
                        Text(marker)
                            .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                            .foregroundStyle(Color(hex: "2DD4A8").opacity(0.7))
                            .frame(width: normalize(14), alignment: .leading)
                        Text(text)
                            .font(.inter(normalize(12), weight: .regular))
                            .foregroundStyle(.colorTextDark.opacity(0.85))
                            .lineSpacing(3)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(normalizeWidth(14))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.white.opacity(0.02))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(.colorTextDark.opacity(0.08), lineWidth: 0.5)
                    )
            )
        }
    }
}

#Preview {
    StreakTutorialSheet()
}
