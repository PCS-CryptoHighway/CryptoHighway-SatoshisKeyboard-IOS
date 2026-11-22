//
//  SKUyanisSatirlari.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Uyanışın OKUNAN üç parçası: yazılan giriş (LINE1 · LINE2), istem
//  ("Tap the keyboard") ve SK·AI satırı. Metinler `SKUyanis.strings`te.
//
//  ⚠ SAAT BAŞLAMADAN ZAMAN ÇİZELGESİ KURULMAZ (ölçüldü 2026-09-24): `paused:
//    true` ile doğan bir `TimelineView(.animation)` kapı `false` olunca
//    YENİDEN AKMADI — intro boş kaldı, AI satırı hiç yazılmadı. Bu yüzden
//    yapraklar başlangıç anını `Date?` değil `Date` alır; ebeveyn saat
//    başlayana kadar yaprağı hiç kurmaz. `paused` yalnız BİTİŞ kapısıdır.
//
//  ═══ ZAMAN: YAPRAKTA, VURUŞ DIŞINDA DURUR (not §4) ══════════════════════════
//  Harf harf yazım `TimelineView(.animation(paused:))` yaprağındadır ve saf
//  `SKUyanisYazim.yazilan(…)` ile hesaplanır — her harf bir `@Published`
//  yayını DEĞİLDİR. Vuruş geçince zaman çizelgesi DURUR (`paused`), yani
//  uyanış bittiğinde ekranda boşa dönen bir saat kalmaz.
//
//  ═══ ÖLÇÜ (prototip → rol) ═════════════════════════════════════════════════
//  Satırlar `text-sm leading-relaxed` (14 px) + `.glow` (10 px amber gölge) ·
//  istem `text-xs uppercase tracking-[0.3em]` + `pulse-amber` (1,6 s,
//  0,55↔1) · AI satırı `text-sm text-data` + `SK·AI` rozeti · imleç
//  `0.55em × 1em`, `blink 1.05s steps(1)`.
//

import SwiftUI

// MARK: - Saf yazım

enum SKUyanisYazim {
    /// Prototipin `typed(text, start, end, elapsed)`i, birebir.
    static func yazilan(_ metin: String, bas: Int, bit: Int, gecen: Int) -> String {
        if gecen <= bas { return "" }
        if gecen >= bit { return metin }
        let oran = Double(gecen - bas) / Double(bit - bas)
        return String(metin.prefix(Int((oran * Double(metin.count)).rounded(.down))))
    }

    /// AI satırının o an görünen harf sayısı (prototipin `aiChars`ı).
    static func aiHarfi(gecen: Int, toplam: Int) -> Int {
        let g = gecen - SKUyanisZamanlari.aiGecikmesiMs
        guard g > 0 else { return 0 }
        return min(toplam, g / SKUyanisAkisi.aiHarfMs)
    }
}

// MARK: - İmleç

/// Prototipin `Cursor`ı: amber blok, 1,05 sn'de bir yanıp söner (steps(1)).
struct SKUyanisImleci: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.525)) { baglam in
            let acik = Int(baglam.date.timeIntervalSinceReferenceDate / 0.525) % 2 == 0
            Rectangle()
                .fill(Color.rdlVurgu)
                .frame(width: normalize(8), height: normalize(16))
                .opacity(acik ? 1 : 0)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - Giriş satırları (intro)

struct SKUyanisGirisSatirlari: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let introBaslangic: Date
    let introTamam: Bool
    let uyandi: Bool
    let introda: Bool

    var body: some View {
        TimelineView(.animation(paused: introTamam)) { baglam in
            let gecen = Int(baglam.date.timeIntervalSince(introBaslangic) * 1000)
            let s1 = SKUyanisMetin.t("uyanis.satir1")
            let s2 = SKUyanisMetin.t("uyanis.satir2")
            let y1 = introTamam ? s1 : SKUyanisYazim.yazilan(s1, bas: SKUyanisZamanlari.satir1BaslamaMs,
                                                             bit: SKUyanisZamanlari.satir1BitisMs, gecen: gecen)
            let y2 = introTamam ? s2 : SKUyanisYazim.yazilan(s2, bas: SKUyanisZamanlari.satir1BitisMs,
                                                             bit: SKUyanisZamanlari.satir2BitisMs, gecen: gecen)
            VStack(alignment: .leading, spacing: normalize(4)) {
                satir(y1, imlec: introda && y1.count < s1.count)
                satir(y2, imlec: y1.count == s1.count && !uyandi)
            }
            .frame(maxWidth: .infinity, minHeight: normalize(56), alignment: .topLeading)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(s1 + " " + s2)
        }
    }

    private func satir(_ metin: String, imlec: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: normalize(2)) {
            Text(verbatim: metin)
                .font(.rdlAile(TemaYonetici.yazi.govde, normalize(14), relativeTo: .subheadline))
                .foregroundStyle(Color.rdlMetin)
                .shadow(color: Color.rdlVurgu.opacity(0.45), radius: normalize(5))
            if imlec { SKUyanisImleci() }
        }
    }
}

// MARK: - İstem (prompt)

struct SKUyanisIstemi: View {
    /// X97 #16: Reduce Motion'da nabız durur, yazı tam görünür (opaklık ve parıltı sabit).
    @Environment(\.accessibilityReduceMotion) private var hareketiAzalt

    var body: some View {
        if hareketiAzalt {
            satir(dalga: 0)
        } else {
            nabizli
        }
    }

    private func satir(dalga: Double) -> some View {
        // M0 ölçüsü (denetim D): 12 · 400 · 0,3 em · büyük harf · ANA metin
        // rengi — etiket rolü (10 · soluk) değil; aralık rolün içinde.
        Text(SKUyanisMetin.t("uyanis.istem"))
            .rdlYazi(.istem)
            .skTekSatir()
            .foregroundStyle(Color.rdlMetin)
            .shadow(color: Color.rdlVurgu.opacity(0.55 * dalga), radius: normalize(7))
    }

    private var nabizli: some View {
        // Tavanlı kadans (`surekli_kare_guard` S1): nabız yumuşak bir opaklık
        // dalgası, kare hızı değil — ortam efektlerinin kanon tavanı yeter.
        TimelineView(.animation(minimumInterval: EffectsSettings.ambientMinInterval(
            maxFPS: EffectsSettings.maxFPS, floor: 1.0 / 30.0
        ))) { baglam in
            // pulse-amber: 1,6 sn, ease-in-out, opaklık 0,55 ↔ 1.
            let faz = baglam.date.timeIntervalSinceReferenceDate
                .truncatingRemainder(dividingBy: 1.6) / 1.6
            let dalga = 0.5 - 0.5 * cos(2 * .pi * faz)
            satir(dalga: dalga)
                .opacity(0.55 + 0.45 * dalga)
        }
    }
}

// MARK: - SK·AI satırı (awake)

struct SKUyanisAISatiri: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let uyanikBaslangic: Date
    /// Cümle akışta `awake`e girerken BİR KEZ seçilir (canlı · çevrimdışı ·
    /// bağlanıyor — `SKUyanisAkisi.aiCumleAnahtari`); her şey gerçek: besleme
    /// OFFLINE ise satır "piyasa canlı" demez, ama yazım ortasında da atlamaz.
    let anahtar: String

    var body: some View {
        govde(SKUyanisMetin.t(anahtar))
    }

    private func govde(_ metin: String) -> some View {
        // Kadans harfin kendisi (42 ms, `.periodic`): kare hızında çizmek
        // için sebep yok. Satır `awake` bitince (strike-offer) söküldüğü için
        // çizelgenin ömrü en çok AI_DELAY + n·42 + OFFER_AFTER_AI kadardır.
        let bitisMs = SKUyanisZamanlari.aiGecikmesiMs + metin.count * SKUyanisAkisi.aiHarfMs
        return TimelineView(.periodic(from: uyanikBaslangic, by: Double(SKUyanisAkisi.aiHarfMs) / 1000)) { baglam in
            let gecen = min(bitisMs, Int(baglam.date.timeIntervalSince(uyanikBaslangic) * 1000))
            let n = SKUyanisYazim.aiHarfi(gecen: gecen, toplam: metin.count)
            if n > 0 {
                HStack(alignment: .firstTextBaseline, spacing: normalize(12)) {
                    Text(verbatim: "SK·AI")
                        .rdlYazi(.rozet)
                        .skSatirSarar(dogalEn: true)
                        .foregroundStyle(Color.rdlVeri.opacity(0.6))
                        .rdlTusIcBoslugu(.rozet, 6)
                        .frame(minHeight: RDLOlcu.rozetYuksekligi)
                        .overlay(RoundedRectangle(cornerRadius: 2).stroke(Color.rdlVeri.opacity(0.6), lineWidth: 1))
                    HStack(alignment: .firstTextBaseline, spacing: normalize(2)) {
                        Text(verbatim: String(metin.prefix(n)))
                            .font(.rdlAile(TemaYonetici.yazi.govde, normalize(14), relativeTo: .subheadline))
                            .foregroundStyle(Color.rdlVeri)
                        if n < metin.count { SKUyanisImleci() }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    SKBilgiDugmesi(kimlik: "landing.ai")
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(metin)
            }
        }
    }
}
