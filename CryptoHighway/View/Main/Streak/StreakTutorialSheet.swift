//
//  StreakTutorialSheet.swift
//  CryptoHighway
//
//  Streak sistemi detaylı tutorial — "kısa, öz, faydalı".
//
//  2026-08-16 — DİL: bu sayfanın TAMAMI ham İngilizceydi (34 dize, sıfır
//  çeviri) ve StreakHub'ın ⓘ'siyle bir dokunuş ötedeydi; yani az önce tek
//  dile getirdiğimiz ekranın hemen yanında karışık dil duruyordu.
//  Tüm dizeler `streak.tut.*` anahtarlarına taşındı (EN+TR lock-step).
//  Bölüm başlıklarındaki `.uppercased()` SÖKÜLDÜ: Swift'in varsayılan
//  büyütmesi "i" → "I" yapar, "İ" yapmaz ("İpuçları" → "IPUÇLARI").
//  Başlıklar artık dosyada zaten büyük harfle durur — deterministik.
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
                    title: AppLocale.t("streak.tut.sec.streak"),
                    bullets: [
                        ("•", AppLocale.t("streak.tut.streak.1")),
                        ("•", AppLocale.t("streak.tut.streak.2")),
                        ("•", AppLocale.t("streak.tut.streak.3")),
                        ("•", AppLocale.t("streak.tut.streak.4")),
                    ]
                )

                // Chain accumulation
                section(
                    title: AppLocale.t("streak.tut.sec.chains"),
                    bullets: [
                        ("•", AppLocale.t("streak.tut.chains.1")),
                        ("•", AppLocale.t("streak.tut.chains.2")),
                        ("•", AppLocale.t("streak.tut.chains.3")),
                        ("•", AppLocale.t("streak.tut.chains.4")),
                    ]
                )

                // Drop multiplier mechanic
                section(
                    title: AppLocale.t("streak.tut.sec.drop"),
                    bullets: [
                        ("→", AppLocale.t("streak.tut.drop.1")),
                        ("=", AppLocale.t("streak.tut.drop.2")),
                        ("=", AppLocale.t("streak.tut.drop.3")),
                        ("=", AppLocale.t("streak.tut.drop.4")),
                        ("⚙", AppLocale.t("streak.tut.drop.5")),
                    ]
                )

                // Daily reward
                section(
                    title: AppLocale.t("streak.tut.sec.daily"),
                    bullets: [
                        ("→", AppLocale.t("streak.tut.daily.1")),
                        ("=", AppLocale.t("streak.tut.daily.2")),
                        ("=", AppLocale.t("streak.tut.daily.3")),
                        ("=", AppLocale.t("streak.tut.daily.4")),
                        ("⚙", AppLocale.t("streak.tut.daily.5")),
                    ]
                )

                // Effort tracking
                section(
                    title: AppLocale.t("streak.tut.sec.effort"),
                    bullets: [
                        ("•", AppLocale.t("streak.tut.effort.1")),
                        ("•", AppLocale.t("streak.tut.effort.2")),
                        ("•", AppLocale.t("streak.tut.effort.3")),
                    ]
                )

                // Streak frames
                section(
                    title: AppLocale.t("streak.tut.sec.frames"),
                    bullets: [
                        ("◦", AppLocale.t("streak.tut.frames.bronze")),
                        ("◦", AppLocale.t("streak.tut.frames.silver")),
                        ("◦", AppLocale.t("streak.tut.frames.gold")),
                        ("◦", AppLocale.t("streak.tut.frames.diamond")),
                    ]
                )

                // Anti-cheat
                section(
                    title: AppLocale.t("streak.tut.sec.anticheat"),
                    bullets: [
                        ("⚠", AppLocale.t("streak.tut.anticheat.1")),
                        ("⚠", AppLocale.t("streak.tut.anticheat.2")),
                        ("⚙", AppLocale.t("streak.tut.anticheat.3")),
                    ]
                )

                // Tips
                section(
                    title: AppLocale.t("streak.tut.sec.tips"),
                    bullets: [
                        ("✦", AppLocale.t("streak.tut.tips.1")),
                        ("✦", AppLocale.t("streak.tut.tips.2")),
                        ("✦", AppLocale.t("streak.tut.tips.3")),
                    ]
                )

                Color.clear.frame(height: normalizeHeight(40))
            }
            .padding(.horizontal, normalizeWidth(24))
            .padding(.top, normalizeHeight(8))
        }
        .background(Color.deepNavy.ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .presentationDetents([.large])
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Circle()
                    .fill(Color.brandCyan)
                    .frame(width: normalize(6), height: normalize(6))
                Text(AppLocale.t("streak.tut.eyebrow"))
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.brandCyan)
                    .tracking(2.5)
            }

            Text(AppLocale.t("streak.tut.title"))
                .font(.inter(normalize(22), weight: .black))
                .foregroundStyle(.colorTextDark)

            Text(AppLocale.t("streak.tut.sub"))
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
            Text(title)   // .uppercased() YOK: Swift "i"yi "I" yapar, "İ" yapmaz
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.5))
                .tracking(2)

            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                ForEach(bullets.indices, id: \.self) { idx in
                    let (marker, text) = bullets[idx]
                    HStack(alignment: .top, spacing: normalizeWidth(10)) {
                        Text(marker)
                            .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                            .foregroundStyle(Color.brandCyan.opacity(0.7))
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
