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
//  Geri sayım YAPRAKTA (X347): havuz kartının «locks …» metni kendi
//  `SKSayacTakvimi(.countdown(deadline:))` takviminde; kart gövdesi saniyede bir
//  kurulmaz (eskiden `simdi` ekranın tek takviminden gelir, bütün ızgara her tikte kurulurdu).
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
                        .skSatirSarar(dogalEn: true)
                        .foregroundStyle(SKArcadeYon.renk(r == "flat" || r == "void" ? nil : r))
                }
            }
            if let seri, seri.count >= 2 {
                // KARAR 62 c: seri "UP 3x" — sayı + sonda `x`. `sk.arcade.serix`
                // Server aynası (`arcade.json` "{{p1}} x{{p2}}"); Server dizeyi
                // "{{p1}} {{p2}}" yapana dek eski `x%@` süzülür. Kasa x'i büyütmez.
                RDLCarpanliMetin(String(format: AppLocale.t("sk.arcade.serix", value: "%@ %@")
                                        .replacingOccurrences(of: "x%@", with: "%@"),
                                      SKArcadeYon.ad(seri.side), SKSayi.carpan(Double(seri.count), dil: AppLocale.paraDili)))
                    .rdlYazi(.rozet)
                    .skSatirSarar(dogalEn: true)
                    .foregroundStyle(SKArcadeYon.renk(seri.side))
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Yan tuş (UP / DOWN · YES / NO)

/// Aksiyon tuşu rolü (M0 §6). Geometri E-2'nin kanonik `SKAksiyonTusu`sundan
/// (tek kaynak: uyanış strike · terminal LONG/SHORT · arcade UP/DOWN); bu
/// sarmalayıcı yalnız arcade/events dilini ekler: yanda üçgen ikon, altta
/// "×1,47 if it wins". Etiket ve renk çağırandan gelir ki Events'in YES/NO'su
/// aynı tuşu giysin.
struct SKYanTus: View {
    let etiket: String
    let sembol: String
    let renk: Color
    let kat: Double?
    let secili: Bool
    let acik: Bool
    let sec: () -> Void

    var body: some View {
        SKAksiyonTusu(etiket: etiket,
                      ikon: .yanda(sembol),
                      altYazi: String(format: AppLocale.t("sk.arcade.kat", value: "%@ if it wins"), SKM3Bicim.kat(kat, dil: AppLocale.paraDili)),
                      renk: renk,
                      bicim: .tus(golge: 6),
                      boy: .esnek(asgariYukseklik: 64),
                      acik: acik,
                      secili: secili,
                      basildi: sec)
    }
}

// MARK: - Miktar çipleri

struct SKMiktarCipleri: View {
    let miktarlar: [Double]
    let secili: Double
    let acik: Bool
    let sec: (Double) -> Void

    var body: some View {
        // #469 (ref402 AX1: beş çip 503 pt, kart 356 pt): çip küçülmez — sığmayan çip alt satıra akar (`SKAkisDuzeni`);
        // L'de beşi tek satırda (görünüm aynı).
        SKAkisDuzeni(aralik: normalizeWidth(6), satirAraligi: normalizeHeight(6)) {
            ForEach(miktarlar, id: \.self) { m in
                let s = m == secili
                Button {
                    hapticFeedback(style: .light)
                    sec(m)
                } label: {
                    Text(verbatim: SKStrikeBicim.dolar(m, dil: AppLocale.paraDili))
                        .rdlYazi(.rozet)
                        .skSatirSarar(dogalEn: true)
                        .monospacedDigit()
                        .foregroundStyle(s ? Color.rdlVurguUstu : Color.rdlVurgu)
                        .rdlTusIcBoslugu(.rozet, 8)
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
                        SKCanliRozeti(durum: havuz.live ? .canli : .cevrimdisi)
                    }
                    HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(6)) {
                        Text(verbatim: SKUyanisFiyat.metin(fiyat, dil: AppLocale.paraDili))
                            .rdlYazi(.kartBasligi)
                            .monospacedDigit()
                            .skTekSatir()
                            .foregroundStyle(Color.rdlMetin)
                        Spacer(minLength: 0)
                        SKSayacTakvimi(.countdown(deadline: kilit)) { an in
                            Text(verbatim: String(format: AppLocale.t("sk.arcade.kilit", value: "locks %@"),
                                                  SKM3Bicim.kalan(kilit, simdi: an.date)))
                                .rdlYazi(.satirMetni)
                                .monospacedDigit()
                                .skTekSatir()
                                .foregroundStyle(Color.rdlSoluk)
                                .accessibilityLabel(String(format: AppLocale.t("sk.arcade.kilit", value: "locks %@"), SKM3Bicim.kalanSesli(kilit, simdi: an.date)))   // X347: VoiceOver kısaltmasız süre
                        }
                    }
                    SKHavuzCubugu(up: havuz.pools.up, down: havuz.pools.down)
                    HStack(spacing: normalizeWidth(4)) {
                        Text(verbatim: "▲ " + SKM3Bicim.kat(SKArcade.odemeKati(h, taraf: .up), dil: AppLocale.paraDili))
                            .foregroundStyle(Color.rdlVeri)
                        Spacer(minLength: 0)
                        Text(verbatim: SKStrikeBicim.dolar(toplam, dil: AppLocale.paraDili))
                            .foregroundStyle(Color.rdlSoluk)
                        Spacer(minLength: 0)
                        Text(verbatim: "▼ " + SKM3Bicim.kat(SKArcade.odemeKati(h, taraf: .down), dil: AppLocale.paraDili))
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
            Text(verbatim: SKStrikeBicim.isaretliDolar(kar, dil: AppLocale.paraDili))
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
