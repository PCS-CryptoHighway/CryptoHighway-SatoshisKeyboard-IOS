//
//  SKArcadeBilesenleri.swift
//  CryptoHighway · Satoshi's Keyboard · M3 ARCADE bileşenleri (I4-A)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `SKHavuzKarti` (22→16 havuzun kartı) · `SKHavuzCubugu` (UP/DOWN payı) ·
//  `SKSonucSeridi` (▲▼■ + "UP x2") · `SKYanTus` (UP/DOWN · YES/NO tuşu) ·
//  `SKJackpotPatlamasi` (küçük taraf kazandı töreni). Kaynak: prototip
//  `screens/Arcade.tsx` (`PoolCard` · `PoolBar` · `ResultStrip` · `SideButton`
//  · `JackpotBurst`) + M0 `arcade` karesi; ölçüler taslaktan, rol tablosundan
//  punto (`RDLYaziRolu`), renk rol adıyla (`rdlVeri` · `rdlZarar` · `rdlVurgu`).
//
//  ═══ HER ŞEY GERÇEK ═══════════════════════════════════════════════════════
//  Havuz sunucunun gerçek girişleridir: kimse yoksa $0 ve yarı yarıya çubuk.
//  Prototipin `crowdPools`u ve `feedLines`i (sahte kalabalık, sahte akış)
//  BURAYA GİRMEZ; "LIVE ENTRIES" bloğu ucu olmadığı için çizilmez
//  (ⓘ `arcade.feed` tasarım işaretli kalır — S4-A).
//
//  ═══ KARE KADANSI ═════════════════════════════════════════════════════════
//  Hiçbir bileşenin KENDİ saati yok: `simdi` ekranın tek
//  `TimelineView(.countdown(deadline:))` takviminden gelir (notu §6).
//  Jackpot töreni `TorenVurusu` — tek atış, `repeatForever` yok.
//

import SwiftUI

// MARK: - Yön

enum SKArcadeYon {
    static func renk(_ taraf: String?) -> Color {
        switch taraf {
        case SKArcadeTaraf.up.rawValue: return .rdlVeri
        case SKArcadeTaraf.down.rawValue: return .rdlZarar
        default: return .rdlSoluk
        }
    }

    static func ad(_ taraf: String) -> String {
        taraf == SKArcadeTaraf.up.rawValue
            ? AppLocale.t("sk.arcade.up", value: "UP")
            : AppLocale.t("sk.arcade.down", value: "DOWN")
    }

    static func glif(_ taraf: String) -> String { taraf == SKArcadeTaraf.up.rawValue ? "▲" : "▼" }
}

// MARK: - Havuz çubuğu

/// UP payı solda (`rdlVeri`), DOWN sağda (`rdlZarar`); toplam 0 ⇒ yarı yarıya.
struct SKHavuzCubugu: View {
    let up: Double
    let down: Double
    var yukseklik: CGFloat = 6

    var body: some View {
        let toplam = up + down
        let pay = toplam > 0 ? up / toplam : 0.5
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.rdlZarar)
                Capsule().fill(Color.rdlVeri).frame(width: max(0, g.size.width * pay))
            }
        }
        .frame(height: normalize(yukseklik))
        .animation(RDLMotion.honest(RDLMotion.reveal), value: pay)
        .accessibilityHidden(true)
    }
}

// MARK: - Sonuç şeridi

/// Son turların yönü: ▲ up · ▼ down · ■ flat/void; ≥ 2 aynı yön ⇒ "UP x2".
struct SKSonucSeridi: View {
    let sonuclar: [String]
    var seri: SKArcadeSeriDTO? = nil

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            HStack(spacing: normalizeWidth(2)) {
                ForEach(Array(sonuclar.enumerated()), id: \.offset) { _, r in
                    Text(verbatim: r == "up" ? "▲" : (r == "down" ? "▼" : "■"))
                        .rdlYazi(.rozet)
                        .skTekSatir()
                        .foregroundStyle(SKArcadeYon.renk(r == "flat" || r == "void" ? nil : r))
                }
            }
            if let seri, seri.count >= 2 {
                Text(verbatim: String(format: AppLocale.t("sk.arcade.serix", value: "%@ x%@"),
                                      SKArcadeYon.ad(seri.side), "\(seri.count)"))
                    .rdlYazi(.rozet)
                    .skTekSatir()
                    .foregroundStyle(SKArcadeYon.renk(seri.side))
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Yan tuş (UP / DOWN · YES / NO)

/// Aksiyon tuşu rolü (M0 §6: 700 · 15 px · .2em · büyük harf · köşe 8 ·
/// 6 px tuş gölgesi). Uyanıştaki `SKArcadeTarafTusu` ile aynı geometri;
/// etiket ve renk çağırandan gelir ki Events'in YES/NO'su aynı tuşu giysin.
struct SKYanTus: View {
    let etiket: String
    let sembol: String
    let renk: Color
    let kat: Double?
    let secili: Bool
    let acik: Bool
    let sec: () -> Void

    var body: some View {
        let kose = RoundedRectangle(cornerRadius: normalize(RDLOlcu.tusKosesi))
        Button {
            SFXManager.shared.haptic(.medium)
            sec()
        } label: {
            VStack(spacing: normalize(4)) {
                HStack(spacing: normalize(6)) {
                    Image(systemName: sembol)
                        .font(.caption.weight(.bold))
                        .accessibilityHidden(true)
                    Text(verbatim: etiket)
                        .rdlYazi(.tus)
                        .skTekSatir()
                }
                Text(verbatim: String(format: AppLocale.t("sk.arcade.kat", value: "%@ if it wins"), SKM3Bicim.kat(kat)))
                    .rdlYazi(.etiket)
                    .skTekSatir()
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
            }
            .foregroundStyle(renk)
            .frame(maxWidth: .infinity, minHeight: normalize(64))
            .background(secili ? Color.rdlVurgu.opacity(0.15) : Color.rdlGirdi, in: kose)
            .overlay(kose.stroke(renk, lineWidth: 2))
            .background(Color.rdlTusGolgesi.clipShape(kose).offset(y: normalize(6)))
            .contentShape(kose)
        }
        .buttonStyle(.plain)
        .disabled(!acik && !secili)
        .compositingGroup()
        .opacity(acik || secili ? 1 : 0.4)
        .accessibilityAddTraits(secili ? [.isButton, .isSelected] : .isButton)
    }
}

// MARK: - Miktar çipleri

struct SKMiktarCipleri: View {
    let miktarlar: [Double]
    let secili: Double
    let acik: Bool
    let sec: (Double) -> Void

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            ForEach(miktarlar, id: \.self) { m in
                let s = m == secili
                Button {
                    hapticFeedback(style: .light)
                    sec(m)
                } label: {
                    Text(verbatim: SKStrikeBicim.dolar(m))
                        .rdlYazi(.rozet)
                        .skTekSatir()
                        .monospacedDigit()
                        .foregroundStyle(s ? Color.rdlVurguUstu : Color.rdlVurgu)
                        .padding(.horizontal, normalizeWidth(8))
                        .frame(minHeight: normalize(28))
                        .background(s ? Color.rdlVurgu : Color.clear,
                                    in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
                        .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                            .stroke(s ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!acik)
                .opacity(acik ? 1 : 0.4)
                // Kapalıysa NEDEN: giriş yapıldı, miktar tur bitene dek sabit (`olu_tap_guard`).
                .accessibilityHint(acik ? "" : AppLocale.t("sk.arcade.miktar.sabit", value: "Stake is set for this round"))
                .accessibilityAddTraits(s ? [.isButton, .isSelected] : .isButton)
            }
        }
    }
}

// MARK: - Havuz kartı

struct SKHavuzKarti: View {
    let havuz: SKArcadeHavuzKartiDTO
    let fiyat: Double?
    let sonuclar: SKArcadeSonuclarDTO?
    let secili: Bool
    let simdi: Date
    let sec: () -> Void

    var body: some View {
        let kilit = SKM3Istemci.an(havuz.round.lockAt)
        let toplam = havuz.pools.up + havuz.pools.down
        let h = SKArcadeHavuzu(up: havuz.pools.up, down: havuz.pools.down)
        Button {
            hapticFeedback(style: .light)
            sec()
        } label: {
            SKYuzeyKarti(yogun: true, aksan: secili ? .rdlVurgu : .rdlCizgi) {
                VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                    HStack(spacing: normalizeWidth(6)) {
                        Text(verbatim: String(format: AppLocale.t("sk.arcade.havuz.baslik", value: "%@ · %@ MIN"),
                                              havuz.name, SKM3Bicim.dakika(havuz.roundMs)))
                            .rdlYazi(.etiket)
                            .skTekSatir()
                            .foregroundStyle(Color.rdlSoluk)
                        Spacer(minLength: 0)
                        SKCanliRozeti(canli: havuz.live)
                    }
                    HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(6)) {
                        Text(verbatim: SKUyanisFiyat.metin(fiyat))
                            .rdlYazi(.kartBasligi)
                            .monospacedDigit()
                            .skTekSatir()
                            .foregroundStyle(Color.rdlMetin)
                        Spacer(minLength: 0)
                        Text(verbatim: String(format: AppLocale.t("sk.arcade.kilit", value: "locks %@"),
                                              SKM3Bicim.kalan(kilit, simdi: simdi)))
                            .rdlYazi(.satirMetni)
                            .monospacedDigit()
                            .skTekSatir()
                            .foregroundStyle(Color.rdlSoluk)
                    }
                    SKHavuzCubugu(up: havuz.pools.up, down: havuz.pools.down)
                    HStack(spacing: normalizeWidth(4)) {
                        Text(verbatim: "▲ " + SKM3Bicim.kat(SKArcade.odemeKati(h, taraf: .up)))
                            .foregroundStyle(Color.rdlVeri)
                        Spacer(minLength: 0)
                        Text(verbatim: SKStrikeBicim.dolar(toplam))
                            .foregroundStyle(Color.rdlSoluk)
                        Spacer(minLength: 0)
                        Text(verbatim: "▼ " + SKM3Bicim.kat(SKArcade.odemeKati(h, taraf: .down)))
                            .foregroundStyle(Color.rdlZarar)
                    }
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .skTekSatir()
                    HStack(spacing: normalizeWidth(6)) {
                        SKSonucSeridi(sonuclar: sonuclar?.results.map(\.result) ?? [], seri: sonuclar?.streak)
                        Spacer(minLength: 0)
                        if havuz.myEntryId != nil {
                            SKRozet(metin: AppLocale.t("sk.arcade.icinde", value: "IN"), renk: .rdlVurgu, bicim: .cerceve)
                        }
                    }
                    .frame(minHeight: RDLOlcu.rozetYuksekligi)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(havuz.live ? 1 : 0.7)
        .accessibilityAddTraits(secili ? [.isButton, .isSelected] : .isButton)
    }
}

// MARK: - Canlı rozeti

/// `● LIVE` (veri rengi) ya da `OFFLINE` (çıplak, soluk) — canlı dil §0.3.
struct SKCanliRozeti: View {
    let canli: Bool

    var body: some View {
        if canli {
            SKRozet(metin: AppLocale.t("sk.m3.rozet.canli", value: "LIVE"), renk: .rdlVeri, bicim: .cerceve, nokta: true)
        } else {
            SKRozet(metin: AppLocale.t("sk.m3.rozet.offline", value: "OFFLINE"), renk: .rdlSoluk, bicim: .ciplak)
        }
    }
}

// MARK: - Jackpot patlaması

/// "JACKPOT" — küçük taraf kazandı (prototip `JackpotBurst`). Tam ekran
/// örtü DEĞİL: sonuç kartının içinde üç vuruşlu tören (`TorenVurusu`,
/// RDLMotion harfleri) + kâr; tören protokolünün dışında ikinci bir host
/// doğmaz (`toren_gating_kapsami_guard`).
struct SKJackpotPatlamasi: View {
    let kar: Double
    @State private var vurus = 0

    var body: some View {
        VStack(spacing: normalize(4)) {
            Text(AppLocale.t("sk.arcade.jackpot", value: "JACKPOT"))
                .rdlYazi(.tus)
                .skTekSatir()
                .foregroundStyle(Color.rdlVurgu)
                .shadow(color: Color.rdlVurgu.opacity(0.6), radius: normalize(6))
            Text(verbatim: SKStrikeBicim.isaretliDolar(kar))
                .rdlYazi(.sonucDegeri)
                .monospacedDigit()
                .skTekSatir()
                .foregroundStyle(Color.rdlVeri)
            Text(AppLocale.t("sk.arcade.jackpot.alt", value: "The smaller side won."))
                .rdlYazi(.satirMetni)
                .skTekSatir()
                .foregroundStyle(Color.rdlVurgu)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalize(8))
        .torenVurusu(tetik: vurus, vurgu: .rdlVurgu, kose: normalize(RDLOlcu.kartKosesi))
        .onAppear { vurus += 1 }
    }
}
