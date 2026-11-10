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

    // MARK: - Madde işareti

    //  2026-08-22 — RDL / PK-gorsel-20: madde işaretlerinin 8'i HAM GLİFTİ
    //  (`⚙` ×3, `⚠` ×2, `✦` ×3) ve `Text(marker)` ile doğrudan basılıyordu.
    //
    //  Bu kozmetik DEĞİL, ÖNGÖRÜLEBİLİRLİK meselesi: `⚙` (U+2699) ve
    //  `⚠` (U+26A0) Unicode'da `Emoji=Yes` taşır. Metin fontunda glif
    //  bulunmazsa iOS RENKLİ EMOJİ sunumuna düşer ve 11pt cyan bir madde
    //  işareti aniden renkli bir emojiye dönüşür — aynı sayfa iki cihazda iki
    //  türlü görünür. RDL "SF Symbol veya RDL token" der.
    //
    //  NEDEN HEPSİ DEĞİL: `•` `◦` `→` `=` düz TİPOGRAFİK karakterlerdir
    //  (`Emoji=No`), emoji sunumuna düşemezler ve drop/daily bölümlerinde
    //  DENKLEM okunuşunu taşırlar ("→ sonra, = eşittir"). Onlara dokunulmadı.
    //
    //  NEDEN AÇIK TİP: işaretin türü karakterden TAHMİN EDİLMEZ, BİLDİRİLİR.
    //  Tüm işaretlere körlemesine `Image(systemName:)` uygulansaydı `•`/`→`/
    //  `=`/`◦` geçerli bir SF Symbol adı olmadığı için BOŞ çizilirdi; ASCII
    //  sezgisiyle dallanmak ise sessizce çürüyen bir sözleşme olurdu.
    private enum Marker {
        case symbol(String)  // SF Symbol adı → Image(systemName:)
        case glyph(String)   // düz tipografik işaret → Text()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(24)) {
                header

                // Core mechanic — what is streak?
                section(
                    title: AppLocale.t("streak.tut.sec.streak"),
                    bullets: [
                        (.glyph("•"), AppLocale.t("streak.tut.streak.1")),
                        (.glyph("•"), AppLocale.t("streak.tut.streak.2")),
                        (.glyph("•"), AppLocale.t("streak.tut.streak.3")),
                        (.glyph("•"), AppLocale.t("streak.tut.streak.4")),
                    ]
                )

                // Chain accumulation
                section(
                    title: AppLocale.t("streak.tut.sec.chains"),
                    bullets: [
                        (.glyph("•"), AppLocale.t("streak.tut.chains.1")),
                        (.glyph("•"), AppLocale.t("streak.tut.chains.2")),
                        (.glyph("•"), AppLocale.t("streak.tut.chains.3")),
                        (.glyph("•"), AppLocale.t("streak.tut.chains.4")),
                    ]
                )

                // Drop multiplier mechanic
                section(
                    title: AppLocale.t("streak.tut.sec.drop"),
                    bullets: [
                        (.glyph("→"), AppLocale.t("streak.tut.drop.1")),
                        (.glyph("="), AppLocale.t("streak.tut.drop.2")),
                        (.glyph("="), AppLocale.t("streak.tut.drop.3")),
                        (.glyph("="), AppLocale.t("streak.tut.drop.4")),
                        (.symbol("gearshape"), AppLocale.t("streak.tut.drop.5")),
                    ]
                )

                // Daily reward
                section(
                    title: AppLocale.t("streak.tut.sec.daily"),
                    bullets: [
                        (.glyph("→"), AppLocale.t("streak.tut.daily.1")),
                        (.glyph("="), AppLocale.t("streak.tut.daily.2")),
                        (.glyph("="), AppLocale.t("streak.tut.daily.3")),
                        (.glyph("="), AppLocale.t("streak.tut.daily.4")),
                        (.symbol("gearshape"), AppLocale.t("streak.tut.daily.5")),
                    ]
                )

                // Effort tracking
                section(
                    title: AppLocale.t("streak.tut.sec.effort"),
                    bullets: [
                        (.glyph("•"), AppLocale.t("streak.tut.effort.1")),
                        (.glyph("•"), AppLocale.t("streak.tut.effort.2")),
                        (.glyph("•"), AppLocale.t("streak.tut.effort.3")),
                    ]
                )

                // Streak frames — GERÇEK merdiven (indeks:1.12).
                //
                // 🔴 Eski hâl DÖRT metal basamak öğretiyordu (Bronze/Silver/
                // Gold/Diamond) ama oyunda öyle bir ad YOK: merdiven
                // `StreakTier` T1…T7 ve tek kaynak `StreakTier.milestones`
                // = [7, 30, 90, 365, 730, 1280]. Altı eşiğin ÜÇÜ (7 · 90 ·
                // 730) eğitimde HİÇ geçmiyordu — oyuncu ilk haftayı, ilk
                // çeyreği ve ikinci yılı bilmiyordu. Ve "Day 1+" bir eşik
                // bile değildi: giriş basamağı 0-6 gündür, ilk ADIM 7'dedir.
                // 🔒 Nöbet: tools/numbers/streak_merdiveni_guard.py — eğitim
                // satırları `milestones` dizisinden TÜRETİLMİŞ olmalı.
                section(
                    title: AppLocale.t("streak.tut.sec.frames"),
                    bullets: StreakTier.milestones.map { gun in
                        (.glyph("◦"), AppLocale.t("streak.tut.frames.day.\(gun)"))
                    }
                )

                // Anti-cheat
                section(
                    title: AppLocale.t("streak.tut.sec.anticheat"),
                    bullets: [
                        (.symbol("exclamationmark.triangle.fill"),
                         AppLocale.t("streak.tut.anticheat.1")),
                        (.symbol("exclamationmark.triangle.fill"),
                         AppLocale.t("streak.tut.anticheat.2")),
                        (.symbol("gearshape"), AppLocale.t("streak.tut.anticheat.3")),
                    ]
                )

                // Tips
                section(
                    title: AppLocale.t("streak.tut.sec.tips"),
                    bullets: [
                        (.symbol("sparkle"), AppLocale.t("streak.tut.tips.1")),
                        (.symbol("sparkle"), AppLocale.t("streak.tut.tips.2")),
                        (.symbol("sparkle"), AppLocale.t("streak.tut.tips.3")),
                    ]
                )

                Color.clear.frame(height: normalizeHeight(40))
            }
            .padding(.horizontal, normalizeWidth(24))
            .padding(.top, normalizeHeight(8))
        }
        .background(Color.rdlDerinlik.ignoresSafeArea())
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
                    .foregroundStyle(Color.brandCyan)
                    .rdlYazi(.bolum)
            }

            Text(AppLocale.t("streak.tut.title"))
                .font(.inter(normalize(20), weight: .black))
                .foregroundStyle(Color.rdlMetin)

            Text(AppLocale.t("streak.tut.sub"))
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(Color.rdlSoluk)
                .lineSpacing(3)
                .padding(.top, normalizeHeight(2))
        }
        .padding(.top, normalizeHeight(12))
    }

    // MARK: - Section

    /// Madde işaretini TÜRÜNE GÖRE çizer. İki dal da aynı RDL aksanını
    /// (`brandCyan` %70) ve aynı 14pt genişlik yuvasını kullanır — dizgi
    /// hizası bozulmasın.
    ///
    /// SF Symbol dalı 11 yerine 10 punto: dolu bir sembol (özellikle
    /// `exclamationmark.triangle.fill`) aynı puntoda tipografik bir işaretten
    /// optik olarak DAHA GENİŞ ve daha ağır okunur; 10pt'de hem 14pt yuvaya
    /// rahat sığar hem de `•`/`→` ile aynı ağırlıkta durur.
    @ViewBuilder
    private func markerView(_ marker: Marker) -> some View {
        switch marker {
        case .symbol(let name):
            Image(systemName: name)
                .font(.system(size: normalize(10), weight: .bold))
                .foregroundStyle(Color.brandCyan.opacity(0.7))
        case .glyph(let glyph):
            Text(glyph)
                .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                .foregroundStyle(Color.brandCyan.opacity(0.7))
        }
    }

    private func section(title: String, bullets: [(Marker, String)]) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            // ⚠ Bu satırda `.uppercased()` YOKTU ve sebebi buraya YAZILMIŞTI:
            //   *"Swift 'i'yi 'I' yapar, 'İ' yapmaz"*. Kusur BİLİNİYORDU ama
            //   tek yerde çözülmüştü — 15 başka saha aynı hatayı yapıyordu.
            //   Artık kural rolde: `.bolum` yerele duyarlı büyütür.
            Text(title)
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlSoluk)

            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                ForEach(bullets.indices, id: \.self) { idx in
                    let (marker, text) = bullets[idx]
                    HStack(alignment: .top, spacing: normalizeWidth(8)) {
                        markerView(marker)
                            .frame(width: normalize(14), alignment: .leading)
                        Text(text)
                            .font(.inter(normalize(12), weight: .regular))
                            .foregroundStyle(Color.rdlMetin.opacity(0.85))
                            .lineSpacing(3)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(normalizeWidth(12))
            .frame(maxWidth: .infinity, alignment: .leading)
            // X60: kart köşesi belirteçten (RDLOlcu.kartKosesi, ölçeksiz) — Streak kartlarıyla (authenticCard) aynı.
            .background(
                RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi)
                    .fill(Color.rdlMetin.opacity(0.02))
                    .overlay(
                        RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi)
                            .strokeBorder(Color.rdlMetin.opacity(0.08), lineWidth: 0.5)
                    )
            )
        }
    }
}

#Preview {
    StreakTutorialSheet()
}
