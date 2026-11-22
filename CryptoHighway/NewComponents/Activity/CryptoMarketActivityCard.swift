//
//  CryptoMarketActivityCard.swift
//  CryptoHighway
//
//  Activity sayfasındaki Crypto Market kartı — Daily Challenge kartının
//  görsel diliyle (HoloFrame, hero glyph, monospace HUD tracker, gradient
//  CTA) hizalı, ama farklı accent (cyan brand) ve gameplay-only compliance
//  vurgusu. Apple Guideline 2.1 + simulated-trading guidance:
//
//   • "GAMEPLAY ONLY" chip (sağ üst, amber warning capsule) — anında
//     görünür, kullanıcı kartı görür görmez "bu gerçek değil" anlar.
//   • Description: "Simulated leverage. Virtual coins. No real money."
//   • Disclaimer footer: "● Simulated environment — gameplay only."
//
//  Footer pill: live "X OPEN" position count (PositionsViewModel'den).
//  CTA: "OPEN MARKET →" cyan gradient — Pro tab'a navigate.
//
//  Performans: HoloFrame uyarısı uyarınca hiç repeatForever yok, sadece
//  position count `.contentTransition(.numericText())`.
//

import SwiftUI

struct CryptoMarketActivityCard: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var positionsVM: PositionsViewModel

    private let cyan  = Color.brandCyan
    private let amber = Color.brandAmber
    private let dark  = Color.inkOnAccent

    // 🔴 MÜHÜRLÜ ÖLÜ BAĞ — SİLİNMEZ (altin_yasasi_allow.txt: OLU-YUZEY,
    //    2026-08-22). Bildirilmiş ama dosyada HİÇ referans edilmiyor;
    //    mühür şunu der: *"silinmez; kullanılırsa ratchet kırmızı yanar ve
    //    sınıflandırma istenir."*
    //
    // ⚠ 2026-09-15: takma adları çizim yerinde adlandırırken betiğim bu
    //   satırı "kullanılmayan bildirim" diye SÖKTÜ ve `altin_yasasi_guard`
    //   aynı turda "KAYIP ÇAPA" diye yakaladı. Bir temizlik betiği MÜHRÜ
    //   bilmez; mührü nöbet bilir. Geri kondu.
    private let gold  = Color.brandGold

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            topRow
            footerRow
            disclaimerLine
        }
        .padding(normalize(12))
        .holoFrame(accent: .cyan, label: AppLocale.t("activity.card.marketOps"))
        .contentShape(Rectangle())
    }

    // MARK: - Top: hero + content + GAMEPLAY ONLY chip

    // sk-grafik-eksen (kabul 59799879, 10-08): çip üst satırda glif + başlık
    // sütunu + ⓘ ile yarışıyordu ve 402 pt'de EN de TR de İKİ SATIRA kırılıp
    // kartı uzatıyordu (kare `tr/30-classic-acilis`). Rozet kırılmaz (§0.3 tek
    // satır sözleşmesi) → çip `skTekSatir()` taşırdı (#470: artık `skSatirSarar(dogalEn: true)`, küçülmez); sığıp sığmadığını SAYI
    // değil `ViewThatFits` ÖLÇER: tam boyuyla sığıyorsa sağ üstte, sığmıyorsa
    // başlık sütununun altında kendi satırında. Dil ya da cihaz değişince
    // karar yeniden ölçülür.
    private var topRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: normalizeWidth(12)) {
                topContent
                Spacer(minLength: 0)
                gameplayOnlyChip
            }
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(alignment: .top, spacing: normalizeWidth(12)) {
                    topContent
                    Spacer(minLength: 0)
                }
                gameplayOnlyChip
            }
        }
    }

    private var topContent: some View {
        HStack(alignment: .top, spacing: normalizeWidth(12)) {
            heroGlyph

            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(AppLocale.t("activity.market.eyebrow"))
                    .foregroundStyle(cyan)
                    .rdlYazi(.satir)

                Text(AppLocale.t("activity.market.subtitle"))
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .skSatirSarar()   // #470: başlık küçülmez, sığmazsa sözcük arasından sarar

                Text(AppLocale.t("activity.market.desc"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.65))
                    .skSatirSarar()   // #470: açıklama iki satırda kesilmez, gerektiği kadar sarar
            }
            // Market Ops anlatısı ⓘ'de (Server `ch.activity.market`, iki katman §4).
            SKBilgiDugmesi(kimlik: "ch.activity.market")
        }
    }

    // MARK: - Footer: positions pill + OPEN MARKET CTA

    private var footerRow: some View {
        // #470: ortak alt satır (yan yana sığmazsa çip üstte, eylem altında) — AX1 «AÇIK · HENÜZ D…» kesilmez.
        ActivityKartAltSatiri { openPositionsPill } eylem: { openMarketCTA }
    }

    // MARK: - Disclaimer line (Apple Guideline 2.1 reinforcement)

    private var disclaimerLine: some View {
        HStack(spacing: normalizeWidth(6)) {
            Image(systemName: "info.circle.fill")
                .font(.system(size: normalize(10), weight: .semibold))
                .foregroundStyle(amber.opacity(0.7))
            Text(AppLocale.t("activity.market.simNote"))
                .font(.system(size: normalize(10), weight: .medium, design: .monospaced))
                .foregroundStyle(Color.rdlMetin.opacity(0.5))
                .tracking(0.5)
            Spacer(minLength: 0)
        }
    }

    // MARK: - Hero glyph (Daily Challenge mirror, cyan accent)

    private var heroGlyph: some View {
        ZStack {
            Circle()
                .stroke(cyan.opacity(0.45), lineWidth: 1)
                .frame(width: normalize(54), height: normalize(54))

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.brandCyan.opacity(0.30), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: normalize(24)
                    )
                )
                .frame(width: normalize(46), height: normalize(46))

            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: normalize(20), weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.brandCyan, Color.brandBlue],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: cyan.opacity(0.6), radius: 6)
        }
        .frame(width: normalize(58), height: normalize(58))
    }

    // MARK: - Canlı dil çipi (Apple 3.1.5(a) sanallık işareti)
    //
    // dil-rol düzeltme turu 2 (Reader 10-06 · plan §0.3 canlı dil): çip
    // "⚠ GAMEPLAY ONLY / YALNIZCA OYUN" diyordu — uyarı ikonu + "sadece oyun".
    // Ne olduğunu söyler: ● LIVE DATA · VIRTUAL $ (sanallık VIRTUAL $'da).
    // Karar: Strategic Marketing · MORNING POWER UP #1209 [1020–1050 sn]
    // ("none of this works if you don't have clarity") — `DERSLER.md` değil,
    // DURUM satırında tam yol.

    private var gameplayOnlyChip: some View {
        Text(AppLocale.t("activity.market.gameplayOnly"))
            .foregroundStyle(cyan)
            .rdlYazi(.satir)
            .skSatirSarar(dogalEn: true)   // #470: rozet doğal eninde — küçülmez, kesilmez, sözcük bölünmez
            .padding(.horizontal, normalizeWidth(6))
            .padding(.vertical, normalizeHeight(4))
            .background(
                Capsule()
                    .stroke(cyan.opacity(0.45), lineWidth: 1)
                    .background(Capsule().fill(cyan.opacity(0.08)))
            )
    }

    // MARK: - Open positions pill

    private var openPositionsPill: some View {
        HStack(spacing: normalizeWidth(6)) {
            Image(systemName: "chart.bar.fill")
                .font(.system(size: normalize(11), weight: .bold))
                .foregroundStyle(cyan)
            // ZERO LAW (Doktrin 2. Kural) — pozisyon SAYISI bir para değeri
            // değil, bir etkinlik sayacıdır: "0 OPEN" yerine EN "NOT YET OPEN",
            // TR "AÇIK · HENÜZ DEĞİL" (Onay 293 kalem 3: TR'de ad önce, « · »,
            // sonra söz; sıra tabloda, `activity.market.openCount.none`).
            // (Pozisyonun kendi $ değeri/PnL'i para yüzeyidir, dokunulmaz.)
            if positionsVM.openPositions.count > 0 {
                Text("\(positionsVM.openPositions.count)")
                    .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .black))
                    .foregroundStyle(Color.rdlMetin)
                    .skSatirSarar(dogalEn: true)   // #470: sayı doğal eninde, küçülmez
                    .contentTransition(.numericText())
                Text(AppLocale.t("activity.market.openCount"))
                    .foregroundStyle(Color.rdlMetin.opacity(0.5))
                    .rdlYazi(.satir)
                    .skSatirSarar()
            } else {
                // #470: AX1 TR «AÇIK · HENÜZ D…» kesiliyordu → küçülmez/kesilmez; sığmazsa sözcük arasından sarar.
                Text(AppLocale.t("activity.market.openCount.none", ZeroLaw.notYet))
                    .foregroundStyle(Color.rdlMetin.opacity(0.5))
                    .rdlYazi(.satir)
                    .skSatirSarar()
            }
        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(6))
        .background(
            Capsule()
                .stroke(cyan.opacity(0.3), lineWidth: 1)
                .background(Capsule().fill(cyan.opacity(0.06)))
        )
    }

    // MARK: - OPEN MARKET CTA

    private var openMarketCTA: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(AppLocale.t("activity.market.open"))
                .foregroundStyle(dark)
                .rdlYazi(.eylem)
            Image(systemName: "arrow.right")
                .font(.system(size: normalize(11), weight: .black))
                .foregroundStyle(dark)
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(6))
        .background(
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color.brandCyan, Color.brandBlue],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        )
        .shadow(color: cyan.opacity(0.4), radius: 6)
    }
}
