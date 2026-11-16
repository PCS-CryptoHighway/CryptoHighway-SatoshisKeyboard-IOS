//
//  SKEventKarti.swift
//  CryptoHighway · Satoshi's Keyboard · M3 EVENTS piyasa kartı (I4-A)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Bir `crypto-line` piyasası (S4-B): "BTC above $81,250 at 00:00 UTC?" ·
//  canlı fiyat · YES/NO tuşları (ORAN, fiyat değil — §9 D3 parimutuel) ·
//  havuz çubuğu · seçince miktar çipleri + AL. Prototip `Events.tsx`
//  `article`; fiyatlama fonksiyonları (`demoYesCents`, `lineYesCents`)
//  GİRMEZ — oran sunucudan (`odds`), miktarla kat çekirdekten (`SKArcade`).
//
//  ═══ KAYNAK İZİ ═══════════════════════════════════════════════════════════
//  Çizgi bir kuraldır; sunucu kodları sabittir (`sourceCodes` = FKWJ4FXX ·
//  EK4RZ0KA, S4-B). Kart ikisini `SKIzKodu` ile LİTERAL taşır (dokununca iz
//  balonu; `kaynak_izi_guard` Y3) ve `baglar.tsv`de bağlıdır.
//

import SwiftUI

struct SKEventKarti: View {
    let piyasa: SKEventPiyasaDTO
    let servis: SKEventServisi

    var body: some View {
        let secim = servis.secim
        let secili = secim?.id == piyasa.id
        let taraf = secili ? secim?.taraf : nil
        let kilit = SKM3Istemci.an(piyasa.lockAt)
        let cozum = SKM3Istemci.an(piyasa.resolvesAt)
        SKYuzeyKarti(yogun: true, aksan: secili ? .rdlVurgu : .rdlCizgi) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                HStack(spacing: normalizeWidth(6)) {
                    SKYuzeyEtiketi(metin: "CRYPTO · RESOLVES WITH THE BINANCE PRICE",
                                   dilAnahtari: "sk.events.kategori", bilgi: "events.contract")
                    Spacer(minLength: 0)
                    if piyasa.acik {
                        // X347: sayaç kendi yaprağında — saniyede yalnız bu metin boyanır (kart ve sayfa kurulmaz).
                        SKSayacTakvimi(.countdown(deadline: kilit)) { an in
                            Text(verbatim: String(format: AppLocale.t("sk.events.kapanis", value: "closes in %@"),
                                                  SKM3Bicim.kalan(kilit, simdi: an.date)))
                                .rdlYazi(.satirMetni)
                                .monospacedDigit()
                                .skTekSatir()
                                .foregroundStyle(Color.rdlSoluk)
                                .accessibilityLabel(String(format: AppLocale.t("sk.events.kapanis", value: "closes in %@"), SKM3Bicim.kalanSesli(kilit, simdi: an.date)))   // X347: VoiceOver kısaltmasız süre
                        }
                    } else {
                        SKRozet(metin: AppLocale.t("sk.events.kilitli", value: "LOCKED"), renk: .rdlVurgu, bicim: .cerceve)
                    }
                }

                Text(verbatim: String(format: AppLocale.t("sk.events.soru", value: "%@ above %@ at %@ UTC?"),
                                      SKDefterSunum.kisaAd(piyasa.symbol), SKUyanisFiyat.metin(piyasa.line, dil: AppLocale.paraDili),
                                      cozum.map { SKM3Istemci.utc($0) } ?? "—"))
                    .rdlYazi(.kartBasligi)
                    .monospacedDigit()
                    .skTekSatir()
                    .foregroundStyle(Color.rdlMetin)

                HStack(spacing: normalizeWidth(6)) {
                    Text(verbatim: String(format: AppLocale.t("sk.events.simdi", value: "now %@"),
                                          SKUyanisFiyat.metin(servis.fiyat(piyasa), dil: AppLocale.paraDili)))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .skTekSatir()
                        .foregroundStyle(Color.rdlSoluk)
                    // Kaynak izi (S4-B `sourceCodes`, sabit): akış FKWJ4FXX ·
                    // parimutuel bölüşüm EK4RZ0KA. Kod LİTERAL çizilir
                    // (`kaynak_izi_guard` Y3: değişkenli çağrı yalnız SK/KaynakIzi'de).
                    SKIzKodu("FKWJ4FXX")
                    SKIzKodu("EK4RZ0KA")
                    Spacer(minLength: 0)
                    SKCanliRozeti(durum: piyasa.live ? .canli : .cevrimdisi)
                }

                HStack(spacing: normalizeWidth(12)) {
                    SKYanTus(etiket: AppLocale.t("sk.events.evet", value: "YES"), sembol: "checkmark", renk: .rdlVeri,
                             kat: taraf == .yes ? servis.kat(piyasa, taraf: .yes, miktar: servis.miktar) : piyasa.odds.yes,
                             secili: taraf == .yes, acik: piyasa.acik) { servis.sec(piyasa.id, .yes) }
                    SKYanTus(etiket: AppLocale.t("sk.events.hayir", value: "NO"), sembol: "xmark", renk: .rdlZarar,
                             kat: taraf == .no ? servis.kat(piyasa, taraf: .no, miktar: servis.miktar) : piyasa.odds.no,
                             secili: taraf == .no, acik: piyasa.acik) { servis.sec(piyasa.id, .no) }
                }

                SKHavuzCubugu(up: piyasa.pools.yes, down: piyasa.pools.no)
                HStack(spacing: normalizeWidth(4)) {
                    Text(verbatim: AppLocale.t("sk.events.evet", value: "YES") + " " + SKStrikeBicim.dolar(piyasa.pools.yes, dil: AppLocale.paraDili))
                        .foregroundStyle(Color.rdlVeri)
                    Spacer(minLength: 0)
                    Text(verbatim: String(format: AppLocale.t("sk.arcade.havuz", value: "pool %@"),
                                          SKStrikeBicim.dolar(piyasa.pools.toplam, dil: AppLocale.paraDili)))
                        .foregroundStyle(Color.rdlSoluk)
                    Spacer(minLength: 0)
                    Text(verbatim: AppLocale.t("sk.events.hayir", value: "NO") + " " + SKStrikeBicim.dolar(piyasa.pools.no, dil: AppLocale.paraDili))
                        .foregroundStyle(Color.rdlZarar)
                }
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .skTekSatir()

                if secili, let taraf {
                    Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                    HStack(spacing: normalizeWidth(8)) {
                        SKMiktarCipleri(miktarlar: servis.stakes, secili: servis.miktar, acik: true) { servis.miktarSec($0) }
                        Spacer(minLength: 0)
                        Text(verbatim: String(format: AppLocale.t("sk.events.odeme", value: "pays %@ if %@"),
                                              SKStrikeBicim.dolar(servis.miktar * servis.kat(piyasa, taraf: taraf, miktar: servis.miktar), dil: AppLocale.paraDili),
                                              taraf == .yes ? AppLocale.t("sk.events.evet", value: "YES") : AppLocale.t("sk.events.hayir", value: "NO")))
                            .rdlYazi(.etiket)
                            .monospacedDigit()
                            .skTekSatir()
                            .foregroundStyle(Color.rdlSoluk)
                    }
                    SKAksiyonTusu(etiket: String(format: AppLocale.t("sk.events.al", value: "BUY %@ · %@"),
                                                 taraf == .yes ? AppLocale.t("sk.events.evet", value: "YES") : AppLocale.t("sk.events.hayir", value: "NO"),
                                                 SKStrikeBicim.dolar(servis.miktar, dil: AppLocale.paraDili)),
                                  bicim: .birincil, boy: .esnek(asgariYukseklik: 44), acik: piyasa.live) { servis.al() }
                        .frame(maxWidth: .infinity)
                }

                if secili, let uyari = servis.uyari {
                    SKYuzeyDurumu(metin: AppLocale.t(uyari.metinAnahtari.0, value: uyari.metinAnahtari.1), renk: .rdlZarar)
                        .frame(maxWidth: .infinity, alignment: .center)
                } else if !piyasa.live, piyasa.acik {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.events.fiyatYok", value: "PRICE OFFLINE · RESOLVES ON LIVE DATA ONLY"))
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
        }
    }
}

// MARK: - Pozisyonlar · çözülenler

struct SKEventPozisyonlari: View {
    let pozisyonlar: [SKEventPozisyonDTO]

    var body: some View {
        SKYuzeyKarti(baslik: "YOUR POSITIONS", dilAnahtari: "sk.events.pozisyonlar", bilgi: "events.contract") {
            if pozisyonlar.isEmpty {
                SKYuzeyDurumu(metin: "EMPTY · NO POSITIONS YET", dilAnahtari: "sk.events.pozisyon.bos")
            } else {
                VStack(spacing: normalizeHeight(6)) {
                    ForEach(pozisyonlar) { p in
                        VStack(alignment: .leading, spacing: normalize(2)) {
                            Text(verbatim: p.market.map { baslik(SKDefterSunum.kisaAd($0.symbol), $0.line, $0.resolvesAt) } ?? p.marketId)
                                .rdlYazi(.satirMetni)
                                .monospacedDigit()
                                .skTekSatir()
                                .foregroundStyle(Color.rdlVurgu)
                            HStack(spacing: normalizeWidth(6)) {
                                Text(verbatim: (p.side == "yes"
                                                ? AppLocale.t("sk.events.evet", value: "YES")
                                                : AppLocale.t("sk.events.hayir", value: "NO"))
                                     + " · " + SKStrikeBicim.dolar(p.stake, dil: AppLocale.paraDili)
                                     + (p.multiple.map { " " + SKM3Bicim.kat($0, dil: AppLocale.paraDili) } ?? ""))
                                    .foregroundStyle(p.side == "yes" ? Color.rdlVeri : Color.rdlZarar)
                                Spacer(minLength: 0)
                                if let kar = p.profit, p.outcome != nil {
                                    Text(verbatim: p.outcome == "refund"
                                         ? AppLocale.t("sk.arcade.iade", value: "refund")
                                         : SKStrikeBicim.isaretliDolar(kar, dil: AppLocale.paraDili))
                                        .foregroundStyle(p.outcome == "win" ? Color.rdlVeri : (p.outcome == "loss" ? Color.rdlZarar : Color.rdlSoluk))
                                } else {
                                    Text(AppLocale.t("sk.events.acik", value: "open"))
                                        .foregroundStyle(Color.rdlSoluk)
                                }
                            }
                            .rdlYazi(.satirMetni)
                            .monospacedDigit()
                            .skTekSatir()
                        }
                    }
                }
            }
        }
    }

    private func baslik(_ ad: String, _ cizgi: Double, _ cozum: String) -> String {
        String(format: AppLocale.t("sk.events.soru", value: "%@ above %@ at %@ UTC?"),
               ad, SKUyanisFiyat.metin(cizgi, dil: AppLocale.paraDili), SKM3Istemci.an(cozum).map { SKM3Istemci.utc($0) } ?? "—")
    }
}

struct SKEventCozulenler: View {
    let sonuclar: [SKEventSonucDTO]

    var body: some View {
        SKYuzeyKarti(baslik: "RESOLVED", dilAnahtari: "sk.events.cozulen", bilgi: "events.page") {
            if sonuclar.isEmpty {
                SKYuzeyDurumu(metin: "EMPTY · NOTHING RESOLVED YET", dilAnahtari: "sk.events.cozulen.bos")
            } else {
                VStack(spacing: normalizeHeight(4)) {
                    ForEach(sonuclar) { s in
                        HStack(spacing: normalizeWidth(6)) {
                            Text(verbatim: String(format: AppLocale.t("sk.events.soru", value: "%@ above %@ at %@ UTC?"),
                                                  SKDefterSunum.kisaAd(s.symbol), SKUyanisFiyat.metin(s.line, dil: AppLocale.paraDili),
                                                  SKM3Istemci.an(s.resolvesAt).map { SKM3Istemci.utc($0) } ?? "—"))
                                .foregroundStyle(Color.rdlSoluk)
                            Spacer(minLength: 0)
                            Text(verbatim: sonucMetni(s) + (s.resolvePrice.map { " · " + SKUyanisFiyat.metin($0, dil: AppLocale.paraDili) } ?? ""))
                                .fontWeight(.bold)
                                .foregroundStyle(s.outcome == "yes" ? Color.rdlVeri : (s.outcome == "no" ? Color.rdlZarar : Color.rdlSoluk))
                        }
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .skTekSatir()
                    }
                }
            }
        }
    }

    private func sonucMetni(_ s: SKEventSonucDTO) -> String {
        if s.status == "VOID" { return AppLocale.t("sk.events.void", value: "VOID") }
        switch s.outcome {
        case "yes": return AppLocale.t("sk.events.evet", value: "YES")
        case "no": return AppLocale.t("sk.events.hayir", value: "NO")
        default: return AppLocale.t("sk.events.duz", value: "FLAT")
        }
    }
}
