//
//  SubscriptionCompareStrip.swift
//  CryptoHighway
//
//  MONEY IN — paywall içi kompakt tier karşılaştırması. Önceden gerçek
//  karşılaştırma yalnız SubscriptionTutorialView'daydı (bir tık ötede
//  gizli); oyuncu tier farkını paywall'da tarayamıyordu.
//
//  DÜZELTME (2026-08-11 skill koşusu + kod doğrulaması):
//   1. "LFA buff" satırı SÖKÜLDÜ — VAR OLMAYAN bir avantajı satıyordu.
//      `signalLevel` (mission.progress.service.ts:49-70) LFA'ya HİÇ dokunmuyor:
//      src/features/lfa/, leaderboard/, refinement/ altında SIFIR referans.
//      iOS'ta yalnız bir rozet rengi + "LEVEL" sayısı (SignalStreakBar,
//      StreakHubView:487). Aboneliğin GERÇEK LFA etkisi lvl10 master item'ları
//      üzerindendir ve o zaten "Masters" satırında yazıyor. Satır hem yanlış
//      hem mükerrerdi; üstelik highlightLast ile Ultimate'te parlatılıyordu.
//   2. "Paragon+" diye bir kademe YOK: Pro firstGrant equipment
//      (tier-grant.config.ts:160-163) ile Ultimate (:186-189) BİREBİR AYNI liste.
//   3. 2. AY GERÇEĞİ eklendi — vitrin ilk ayı gösterip aylık teslimi
//      gizliyordu: Basic hiç ekipman almaz (:129), Premium/Pro Standard'a
//      DÜŞER (:148, :174), yalnız Ultimate Paragon'da kalır (:202-205).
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
        Row(label: "Month 2+ Gold", values: ["200", "2K", "10K", "1M"], highlightLast: false),
        Row(label: "First gear", values: ["1", "All Std", "Paragon", "Paragon"], highlightLast: false),
        Row(label: "Month 2+ gear", values: ["—", "All Std", "All Std", "Paragon"], highlightLast: true),
        Row(label: "Masters", values: ["—", "1", "2", "4"], highlightLast: false),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(AppLocale.t("purchase.subs.compare"))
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
            //
            // 2026-08-11: eski cümle "MAX'a tırmanış 316-640 gün" diyordu; o eşikler
            // signalLevel'in eşikleri (mission.progress.service.ts:8-9) ve signalLevel
            // LFA'ya HİÇ dokunmuyor — yani "MAX" bir rozet rengi. Satılmayan bir zirveyi
            // çıpa yapmak fiyat-uydurma sınıfına girer. Cümle, aboneliğin GERÇEKTEN
            // verdiği şeye ve GERÇEKTEN veremediği şeye indirildi.
            Text("Ultimate hands you the gear on day one. It cannot hand you the streak — that one is only ever yours.")
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(Color.tierUltimate.opacity(0.9))
        }
        // Yatay padding EKLEME — SubscriptionsContent kartlarıyla aynı
        // seviyede durur, dış konteyner padler (çift-pad önlenir).
    }
}
