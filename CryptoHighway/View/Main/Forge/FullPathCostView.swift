//
//  FullPathCostView.swift
//  CryptoHighway
//
//  Bileşik-maliyet şeffaflığı — bir item'ın 0 → Primal yolunun TAM fiyatı
//  tek ekranda. İki iş birden görür:
//   • Oyuncu güveni (MONEY IN): fiyat merdiveni deterministik ve önden
//     görünür — "kumar değil, yol" hissi satın alma güvenini büyütür.
//   • Apple review kanıtı: randomized pricing yok, gizli maliyet yok,
//     Primal satın alınamaz — yalnız dövülür.
//
//  Rakamlar backend formüllerinin birebir aynası (RefinementViewModel
//  generateLocalPreview ile aynı kaynak): seviye L'ye çıkış = L GOLD +
//  L×1e9 P1X. Segment toplamı kapalı-form Σ — magic literal yok.
//  Tamamen STATİK ekran: animasyon yok, 120Hz bütçesine sıfır yük.
//

import SwiftUI

struct FullPathCostView: View {

    // MARK: - Segment modeli (kapalı-form toplamlar)

    private struct PathSegment: Identifiable {
        let id: String
        let title: String
        let span: String
        let firstTarget: Int
        let lastTarget: Int
        let chanceNote: String
        let extrasNote: String?

        /// Σ firstTarget...lastTarget — seviye L'ye çıkış L GOLD olduğundan
        /// segmentin GOLD toplamı aritmetik seri toplamıdır.
        var goldTotal: Int {
            let count = lastTarget - firstTarget + 1
            return (firstTarget + lastTarget) * count / 2
        }

        /// Seviye başına P1X = L × 1e9 → segment toplamı goldTotal × 1e9.
        var p1xTotal: Double { Double(goldTotal) * 1_000_000_000 }

        /// Tier rengi TierDisplayInfo'dan çözülür — palet tek kaynak.
        var accent: Color { TierDisplayInfo.from(internalLevel: firstTarget).color }
    }

    /// Yolun 4 kademesi. Eşikler TierConstants'tan (standardMax 10,
    /// paragonMax 1010, ancientMax 11010) — burada türetilmiş aralıklar.
    private static let segments: [PathSegment] = [
        PathSegment(
            id: "standard",
            title: "STANDARD",
            span: "+1 → +9",
            firstTarget: 1,
            lastTarget: TierConstants.standardMax - 1,
            chanceNote: AppLocale.t("forge.path.chance.deterministic"),
            extrasNote: AppLocale.t("forge.path.extras.copyAllowed")
        ),
        PathSegment(
            id: "paragon",
            title: "PARAGON",
            span: "Paragon +0 → +999",
            firstTarget: TierConstants.standardMax,
            lastTarget: TierConstants.paragonMax - 1,
            chanceNote: AppLocale.t("forge.path.chance.shownBefore"),
            extrasNote: AppLocale.t("forge.path.extras.sacrifice")
        ),
        PathSegment(
            id: "ancient",
            title: "ANCIENT",
            span: "Ancient +0 → +9999",
            firstTarget: TierConstants.paragonMax,
            lastTarget: TierConstants.ancientMax - 1,
            chanceNote: AppLocale.t("forge.path.chance.always25"),
            extrasNote: AppLocale.t("forge.path.extras.sacrificeFire")
        ),
        PathSegment(
            id: "primal",
            title: AppLocale.t("forge.primalAncient"),
            span: "The summit",
            firstTarget: TierConstants.ancientMax,
            lastTarget: TierConstants.ancientMax,
            chanceNote: AppLocale.t("forge.path.chance.always25"),
            extrasNote: AppLocale.t("forge.path.extras.sacrificeFire")
        ),
    ]

    private var totalGold: Int { Self.segments.reduce(0) { $0 + $1.goldTotal } }
    private var totalP1x: Double { Double(totalGold) * 1_000_000_000 }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            ScrollView(showsIndicators: false) {
                VStack(spacing: normalizeHeight(16)) {
                    header
                        .padding(.top, normalizeHeight(24))

                    ForEach(Self.segments) { segment in
                        segmentCard(segment)
                    }

                    totalCard

                    complianceFooter
                        .padding(.top, normalizeHeight(4))

                    Spacer().frame(height: normalizeHeight(32))
                }
                // 🔴 SAYFA KENARI HİZAYA ÇEKİLDİ (20pt → 16pt · 2026-09-15 · hüküm 21.233)
                //    39 sayfanın 32'si 16pt; bu sayfaya girince bütün
                //    içerik 4pt içeri kayıyordu.
                .padding(.horizontal, normalizeWidth(16))
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: normalizeHeight(8)) {
            Text(AppLocale.t("forge.fullPath.title"))
                .foregroundStyle(Color.brandCyan)
                .rdlYazi(.bolum)

            Text(AppLocale.t("forge.fullPath.subtitle"))
                .font(.inter(normalize(16), weight: .black))
                .foregroundStyle(Color.rdlMetinYumusak)
                .tracking(1)

            Text(AppLocale.t("forge.path.honesty"))
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(Color.brandMuted)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.horizontal, normalizeWidth(12))
        }
    }

    // MARK: - Segment card

    private func segmentCard(_ segment: PathSegment) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Circle()
                    .fill(segment.accent)
                    .frame(width: normalize(6), height: normalize(6))
                Text(segment.title)
                    .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                    .foregroundStyle(segment.accent)
                    .tracking(2)
                Spacer()
                Text(segment.span)
                    .font(.system(size: normalize(10), weight: .semibold, design: .monospaced))
                    .foregroundStyle(Color.brandMuted)
            }

            HStack(spacing: 0) {
                costColumn(label: AppLocale.t("currency.gold.name"), value: exactNumber(segment.goldTotal))
                costDivider
                costColumn(label: "P1X", value: compactNumber(segment.p1xTotal))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(segment.chanceNote)
                    .font(.system(size: normalize(9), weight: .semibold, design: .monospaced))
                    .foregroundStyle(Color.rdlMetinYumusak.opacity(0.6))
                if let extras = segment.extrasNote {
                    Text(extras)
                        .font(.system(size: normalize(9), weight: .medium, design: .monospaced))
                        .foregroundStyle(Color.brandMuted.opacity(0.85))
                }
            }
        }
        .padding(normalizeWidth(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill((TemaYonetici.ortak.etkinTema == .pro ? Color.bgDeepEnd.opacity(0.42) : Color.rdlKart))
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(segment.accent)
                        .frame(width: 2)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(segment.accent.opacity(0.18), lineWidth: 0.5)
                )
                .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
        )
    }

    // MARK: - Total card

    private var totalCard: some View {
        VStack(spacing: normalizeHeight(8)) {
            Text(AppLocale.t("forge.fullPath.total"))
                .foregroundStyle(Color.brandCyan)
                .rdlYazi(.bolum)

            HStack(spacing: 0) {
                costColumn(label: AppLocale.t("currency.gold.name"), value: exactNumber(totalGold), emphasized: true)
                costDivider
                costColumn(label: "P1X", value: compactNumber(totalP1x), emphasized: true)
            }
        }
        .padding(.vertical, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(12))
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.brandCyan.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(Color.brandCyan.opacity(0.35), lineWidth: 0.7)
                )
        )
    }

    // MARK: - Compliance footer

    private var complianceFooter: some View {
        VStack(spacing: normalizeHeight(6)) {
            Text(AppLocale.t("forge.path.fixedPrices"))
                .font(.system(size: normalize(9), weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.brandMuted)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
            Text(AppLocale.t("forge.fullPath.primalLaw"))
                .foregroundStyle(Color.rdlMetinYumusak.opacity(0.7))
                .rdlYazi(.mantra)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - Bileşenler

    private func costColumn(label: String, value: String, emphasized: Bool = false) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.inter(normalize(9), weight: .bold))
                .foregroundStyle(Color.brandMuted.opacity(0.8))
                .tracking(1.5)
            Text(value)
                .font(.system(
                    size: normalize(emphasized ? 18 : 15),
                    weight: .black,
                    design: .monospaced
                ))
                .foregroundStyle(emphasized ? Color.brandCyan : Color.rdlMetinYumusak)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity)
    }

    private var costDivider: some View {
        Rectangle()
            .fill(Color.textBright.opacity(0.06))
            .frame(width: 0.5, height: normalize(28))
    }

    // MARK: - Formatlayıcılar

    /// GOLD — tam sayı, binlik ayraçlı (kanıt niteliği: yuvarlama yok).
    /// Locale en_US_POSIX — modal dili İngilizce, ayraç cihazdan bağımsız.
    private func exactNumber(_ v: Int) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.locale = Locale(identifier: "en_US_POSIX")
        return nf.string(from: NSNumber(value: v)) ?? "\(v)"
    }

    /// P1X — kompakt K/M/B/T/Q (1e9 çarpanlı toplamlar tam yazımda taşar).
    private func compactNumber(_ v: Double) -> String {
        let units: [(Double, String)] = [
            (1e15, "Q"), (1e12, "T"), (1e9, "B"), (1e6, "M"), (1e3, "K"),
        ]
        for (magnitude, suffix) in units where v >= magnitude {
            let scaled = v / magnitude
            return scaled >= 100
                ? String(format: "%.0f%@", scaled, suffix)
                : String(format: "%.1f%@", scaled, suffix)
        }
        return String(format: "%.0f", v)
    }
}

#Preview {
    FullPathCostView()
}
