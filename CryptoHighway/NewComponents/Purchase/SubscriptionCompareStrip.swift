//
//  SubscriptionCompareStrip.swift
//  CryptoHighway
//
//  MONEY IN — paywall içi kompakt tier karşılaştırması. Önceden gerçek
//  karşılaştırma yalnız SubscriptionTutorialView'daydı (bir tık ötede
//  gizli); oyuncu tier farkını paywall'da tarayamıyordu. Bu şerit satışın
//  kalbi olan üç ekseni tek bakışta verir: envanter sıçraması, aylık
//  musluk, GRIND ATLAMA (LFA buff — ücretsizde 316-640 gün seri ister;
//  Pro/Premium 14 günde, Ultimate ANINDA MAX).
//
//  Değerler backend tier-grant.config.ts + mission.progress.service.ts
//  ile birebir hizalı — değişirse burası da güncellenir (tek ekran, statik).
//  Statik grid: animasyon yok, 120Hz bütçesine etkisi sıfır.
//

import SwiftUI

struct SubscriptionCompareStrip: View {
    private struct Row {
        let label: String
        let values: [String]
        /// Ultimate kolonunu parlatan satır (kanca satırları).
        let highlightLast: Bool
    }

    private static let tiers = ["BASIC", "PREMIUM", "PRO", "ULTIMATE"]
    private static let tierColors: [Color] = [.brand, .tierPremium, .tierPro, .tierUltimate]

    private static let rows: [Row] = [
        Row(label: "First drop", values: ["1K", "10K", "100K", "10M"], highlightLast: true),
        Row(label: "Every month", values: ["200", "2K", "10K", "1M"], highlightLast: false),
        Row(label: "Equipment", values: ["1", "All Std", "Paragon", "Paragon+"], highlightLast: false),
        Row(label: "Masters", values: ["—", "1", "2", "4"], highlightLast: false),
        Row(label: "LFA buff", values: ["—", "Lv2 · 14d", "Lv3 · 14d", "MAX · Day 1"], highlightLast: true),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text("COMPARE TIERS")
                .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                .foregroundStyle(.white.opacity(0.55))
                .tracking(2)

            VStack(spacing: 0) {
                // Başlık satırı — tier renkleri
                HStack(spacing: 0) {
                    Text("")
                        .frame(width: normalizeWidth(86), alignment: .leading)
                    ForEach(Array(Self.tiers.enumerated()), id: \.offset) { i, name in
                        Text(name)
                            .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                            .foregroundStyle(Self.tierColors[i])
                            .tracking(0.5)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, normalizeHeight(8))

                ForEach(Array(Self.rows.enumerated()), id: \.offset) { rowIndex, row in
                    HStack(spacing: 0) {
                        Text(row.label)
                            .font(.inter(normalize(10), weight: .semibold))
                            .foregroundStyle(.white.opacity(0.65))
                            .frame(width: normalizeWidth(86), alignment: .leading)

                        ForEach(Array(row.values.enumerated()), id: \.offset) { col, value in
                            Text(value)
                                .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                                .foregroundStyle(
                                    row.highlightLast && col == 3
                                        ? Self.tierColors[3]
                                        : .white.opacity(0.85)
                                )
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.vertical, normalizeHeight(7))
                    .background(
                        rowIndex.isMultiple(of: 2)
                            ? Color.white.opacity(0.03)
                            : Color.clear
                    )
                }
            }
            .padding(.horizontal, normalizeWidth(10))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.white.opacity(0.03))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )

            // Karar dili (as-built hüküm): emek KÜÇÜLTÜLMEZ, kapsam söylenir.
            // "Free players grind X" kıyası oyuncunun kendi yolunu aşağılıyordu.
            Text("The climb to MAX is 316–640 day streaks. Ultimate hands you the gear on day one — the climb stays yours.")
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(Color.tierUltimate.opacity(0.9))
        }
        // Yatay padding EKLEME — SubscriptionsContent kartlarıyla aynı
        // seviyede durur, dış konteyner padler (çift-pad önlenir).
    }
}
