//
//  SKLaunchDetayi.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · seçili tokenin detayı (I4-B)
//
//  Prototip `TokenDetail`: başlık · fiyat / mcap / holders · mezuniyet ·
//  mum grafiği (`SKMumGrafigi`) · bonding curve yolu (`SKBaglanmaEgrisi`) ·
//  ücret satırı · ALIM (tek birincil) · çanta (sat %25/%50/%100, ikincil) ·
//  kurucu bloğu (ücret talebi, lansman çantası → rug onayı) · işlemler
//  (ad yok). Her sayı sunucudan: `valueIfSoldNowUsd`, `pnlUsd`, `feeBpsNow`.
//

import SwiftUI

struct SKLaunchDetayi: View {
    @Bindable var model: SKLaunchModeli
    let kart: SKLansmanKartiDTO
    @State private var alCercevesi: CGRect = .zero

    private var d: SKLansmanDetayiDTO? { model.detay?.id == kart.id ? model.detay : nil }

    var body: some View {
        SKYuzeyKarti(baslik: SKPiyasaBicim.ticker(kart.ticker), bilgi: "launch.status", rozet: SKTokenDurum.rozet(kart.status)) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(spacing: normalizeWidth(8)) {
                    SKTokenGlifi(ticker: kart.ticker, glyph: kart.glyph, buyuk: true)
                    VStack(alignment: .leading, spacing: normalize(2)) {
                        Text(verbatim: kart.name).rdlYazi(.kartBasligi).foregroundStyle(Color.rdlMetin).skTekSatir()
                        Text(verbatim: (kart.mine ? SKPiyasaMetin.t("sk.m3.piyasa.detay.senin", "BY YOU") : SKPiyasaMetin.t("sk.m3.piyasa.detay.anonim", "BY A PLAYER"))
                             + " · " + SKPiyasaBicim.once(Date().timeIntervalSince(SKPiyasaBicim.tarih(kart.launchedAt) ?? Date())) + " " + SKPiyasaMetin.t("sk.m3.piyasa.once", "AGO"))
                            .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                        Text(SKPiyasaMetin.t("sk.m3.piyasa.detay.sanal", "VIRTUAL TOKEN · NOTHING MINTED"))
                            .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    }
                }
                HStack(alignment: .top, spacing: normalizeWidth(8)) {
                    sutun("sk.m3.piyasa.detay.fiyat", "PRICE", SKPiyasaBicim.dolarFiyat(d?.curve.priceUsd ?? kart.priceUsd, dil: AppLocale.paraDili), bilgi: "launch.curve")
                    sutun("sk.m3.piyasa.mcap", "MCAP", SKStrikeBicim.dolar(kart.marketCapUsd, dil: AppLocale.paraDili))
                    sutun("sk.m3.piyasa.holders", "HOLDERS", SKSayi.sayi(Double(kart.holders), hane: 0, dil: AppLocale.paraDili))
                }

                // Mezuniyet
                if let e = d?.curve {
                    HStack(spacing: normalizeWidth(6)) {
                        Text(verbatim: e.graduated
                             ? SKPiyasaMetin.t("sk.m3.piyasa.mezun.oldu", "GRADUATED · TRADING ON THE POOL")
                             : SKStrikeBicim.dolar(e.raisedUsd, dil: AppLocale.paraDili) + " " + SKPiyasaMetin.t("sk.m3.piyasa.mezun.toplandi", "RAISED OF") + " " + SKStrikeBicim.dolar(e.graduationUsd, dil: AppLocale.paraDili))
                            .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                        SKBilgiDugmesi(kimlik: "launch.graduation")
                        Spacer(minLength: 0)
                    }
                    SKMezuniyetCubugu(oran: e.graduation, durum: kart.status)
                }

                if let d, !d.candles.isEmpty {
                    SKMumGrafigi(mumlar: d.candles).frame(height: normalizeHeight(150))
                } else {
                    SKYuzeyDurumu(metin: SKPiyasaMetin.t("sk.m3.piyasa.grafik.bos", "NO CANDLES YET"))
                }
                if let d {
                    SKYuzeyEtiketi(metin: "BONDING CURVE", dilAnahtari: "sk.m3.piyasa.egri", bilgi: "launch.curve")
                    SKBaglanmaEgrisi(egri: d.curve, serit: d.tape, durum: kart.status).frame(height: normalizeHeight(72))
                    HStack(spacing: normalizeWidth(6)) {
                        Text(verbatim: SKPiyasaMetin.t("sk.m3.piyasa.ucret.simdi", "FEE NOW") + " " + SKPiyasaBicim.bps(d.curve.feeBpsNow, dil: AppLocale.paraDili))
                            .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(d.curve.feeBpsNow > 100 ? Color.rdlKor : Color.rdlMetin).skTekSatir()
                        SKBilgiDugmesi(kimlik: "launch.sniper")
                        Text(SKPiyasaMetin.t("sk.m3.piyasa.ucret.yarisi", "HALF TO THE CREATOR"))
                            .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                        SKBilgiDugmesi(kimlik: "launch.fees")
                        Spacer(minLength: 0)
                    }
                }

                // ALIM — tek birincil
                SKYuzeyEtiketi(metin: "BUY", dilAnahtari: "sk.m3.piyasa.al", bilgi: "launch.curve")
                HStack(spacing: normalizeWidth(6)) {
                    ForEach(SKLaunchModeli.alimTutarlari, id: \.self) { t in
                        SKSecimCipi(metin: SKStrikeBicim.dolar(Double(t), dil: AppLocale.paraDili), secili: model.alimTutari == t) { model.alimTutari = t }
                    }
                }
                // HATA YERİNDE: yalnız BUY'ın reddi; öteki tuşlarınki kendi üstünde.
                SKPiyasaHataSatiri(metin: model.hataMetni(.al))
                SKPiyasaBirincilTus(metin: SKPiyasaMetin.t("sk.m3.piyasa.al.tus", "BUY") + " " + SKPiyasaBicim.ticker(kart.ticker) + " · " + SKStrikeBicim.dolar(Double(model.alimTutari), dil: AppLocale.paraDili),
                                    acik: kart.status != "expired",
                                    sebep: SKPiyasaHatasi.lansmanBitti.metin,
                                    yukleniyor: model.yukleniyor) {
                    Task {
                        if await model.al() {
                            SKSesCalar.ortak.cal(.thock, kazanc: 0.7)
                            SFXManager.shared.haptic(.successPop)
                            if alCercevesi != .zero {
                                SKParcacikHavuzu.ortak.yay(.spark, nokta: CGPoint(x: alCercevesi.midX, y: alCercevesi.midY), sayi: 18, guc: 0.9)
                            }
                        }
                    }
                }
                .background(GeometryReader { g in
                    Color.clear.onAppear { alCercevesi = g.frame(in: .global) }
                        .onChange(of: g.frame(in: .global)) { _, y in alCercevesi = y }
                })

                // ÇANTA
                if let d, let c = d.bag, c.amount - c.devAmount > 0 {
                    Divider().overlay(Color.rdlCizgi)
                    SKYuzeyEtiketi(metin: "YOUR BAG", dilAnahtari: "sk.m3.piyasa.canta", bilgi: "launch.bags")
                    SKPiyasaSatiri(etiket: SKPiyasaMetin.t("sk.m3.piyasa.canta.adet", "TOKENS"), deger: SKPiyasaBicim.adet(c.amount - c.devAmount, dil: AppLocale.paraDili))
                    SKPiyasaSatiri(etiket: SKPiyasaMetin.t("sk.m3.piyasa.canta.maliyet", "COST"), deger: SKStrikeBicim.dolar(c.costUsd, dil: AppLocale.paraDili))
                    SKPiyasaSatiri(etiket: SKPiyasaMetin.t("sk.m3.piyasa.canta.simdiSatilsa", "IF SOLD NOW"),
                                   deger: SKStrikeBicim.dolar(c.valueIfSoldNowUsd, dil: AppLocale.paraDili) + " (" + SKStrikeBicim.isaretliDolar(c.pnlUsd, dil: AppLocale.paraDili) + ")",
                                   renk: skPiyasaRengi(c.pnlUsd))
                    SKPiyasaHataSatiri(metin: model.hataMetni(.sat))
                    HStack(spacing: normalizeWidth(6)) {
                        ForEach([0.25, 0.5, 1.0], id: \.self) { o in
                            SKPiyasaIkincilTus(metin: SKPiyasaMetin.t("sk.m3.piyasa.canta.sat", "SELL") + " " + SKSayi.bps(o * 10_000, dil: AppLocale.paraDili, hane: 0...0), renk: .rdlZarar, yukleniyor: model.yukleniyor) {
                                Task {
                                    if let geri = await model.sat(oran: o) {
                                        let kazandi = (model.detay?.bag?.pnlUsd ?? 0) >= 0
                                        SKSesCalar.ortak.cal(kazandi ? .chime : .hiss, kazanc: 0.45)
                                        if alCercevesi != .zero {
                                            SKParcacikHavuzu.ortak.yay(kazandi ? .keycap : .steam, nokta: CGPoint(x: alCercevesi.midX, y: alCercevesi.midY), sayi: 16, guc: 0.8)
                                        }
                                        _ = geri
                                    }
                                }
                            }
                        }
                    }
                }

                // KURUCU
                if let d, d.creatorIsYou {
                    Divider().overlay(Color.rdlCizgi)
                    SKYuzeyEtiketi(metin: "YOUR LAUNCH", dilAnahtari: "sk.m3.piyasa.lansman", bilgi: "launch.fees")
                    if let u = d.creatorFees {
                        SKPiyasaHataSatiri(metin: model.hataMetni(.talep))
                        HStack(spacing: normalizeWidth(6)) {
                            SKPiyasaSatiri(etiket: SKPiyasaMetin.t("sk.m3.piyasa.lansman.ucret", "CREATOR FEES"), deger: SKStrikeBicim.dolar(u.unpaidUsd, dil: AppLocale.paraDili), renk: .rdlVurgu)
                            SKPiyasaIkincilTus(metin: u.claimedToday ? SKPiyasaMetin.t("sk.m3.piyasa.lansman.talepEdildi", "CLAIMED TODAY") : SKPiyasaMetin.t("sk.m3.piyasa.lansman.talep", "CLAIM"),
                                               acik: !u.claimedToday && u.unpaidUsd >= 0.01,
                                               sebep: u.claimedToday ? SKPiyasaHatasi.bugunTalepEdildi.metin : SKPiyasaHatasi.talepYok.metin,
                                               yukleniyor: model.yukleniyor) {
                                Task {
                                    if let n = await model.ucretTalepEt(), n > 0 {
                                        SKSesCalar.ortak.cal(.chime, kazanc: 0.5)
                                        SFXManager.shared.haptic(.successPop)
                                    }
                                }
                            }
                            .frame(width: normalizeWidth(130))
                        }
                    }
                    if let c = d.bag, c.devAmount > 0 {
                        SKPiyasaSatiri(etiket: SKPiyasaMetin.t("sk.m3.piyasa.lansman.canta", "LAUNCH BAG"), deger: SKPiyasaBicim.adet(c.devAmount, dil: AppLocale.paraDili))
                        SKPiyasaHataSatiri(metin: model.hataMetni(.lansmanCantasi))
                        SKPiyasaIkincilTus(metin: model.rugOnayi
                                           ? SKPiyasaMetin.t("sk.m3.piyasa.lansman.rugOnay", "CONFIRM · SELL THE WHOLE LAUNCH BAG")
                                           : SKPiyasaMetin.t("sk.m3.piyasa.lansman.rug", "SELL THE LAUNCH BAG"),
                                           renk: .rdlZarar, yukleniyor: model.yukleniyor) {
                            if model.rugOnayi {
                                Task {
                                    if await model.sat(oran: 1, dev: true) != nil {
                                        SKSesCalar.ortak.cal(.hiss, kazanc: 0.5)
                                        if alCercevesi != .zero {
                                            SKParcacikHavuzu.ortak.yay(.steam, nokta: CGPoint(x: alCercevesi.midX, y: alCercevesi.midY), sayi: 16, guc: 0.8)
                                        }
                                    }
                                }
                            } else {
                                model.rugOnayi = true
                            }
                        }
                        HStack(spacing: normalizeWidth(6)) {
                            Text(model.rugOnayi
                                 ? SKPiyasaMetin.t("sk.m3.piyasa.lansman.rugUyari", "A DROP OF A FIFTH OR MORE IS LOGGED AS RUG")
                                 : SKPiyasaMetin.t("sk.m3.piyasa.lansman.rugKural", "THE SALE SHOWS ON THE TAPE AS THE CREATOR'S"))
                                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            SKBilgiDugmesi(kimlik: "launch.rug")
                        }
                    } else {
                        SKYuzeyDurumu(metin: SKPiyasaMetin.t("sk.m3.piyasa.lansman.cantaYok", "LAUNCH BAG SOLD OR NO DEV BUY"))
                    }
                    if d.vestPct > 0 {
                        HStack(spacing: normalizeWidth(6)) {
                            Text(verbatim: SKSayi.bps(Double(d.vestPct) * 100, dil: AppLocale.paraDili, hane: 0...0) + " " + SKPiyasaMetin.t("sk.m3.piyasa.lansman.kilitli", "OF THE SUPPLY VESTS FOR YOU · NOT SELLABLE YET"))
                                .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                            SKBilgiDugmesi(kimlik: "launch.vesting")
                        }
                    }
                }

                // İŞLEMLER
                if let d {
                    Divider().overlay(Color.rdlCizgi)
                    SKYuzeyEtiketi(metin: "TRADES · NO NAMES", dilAnahtari: "sk.m3.piyasa.islemler", bilgi: "manip.records")
                    if d.tape.isEmpty {
                        SKYuzeyDurumu(metin: SKPiyasaMetin.t("sk.m3.piyasa.serit.bos", "EMPTY · NO TRADES YET"))
                    }
                    ForEach(Array(d.tape.suffix(10).reversed())) { t in
                        HStack(spacing: normalizeWidth(6)) {
                            // Blok 383: yaş saat sınırsız — sütun en az 40, yaş kesilmez (KARAR 97).
                            Text(verbatim: SKPiyasaBicim.once(Date().timeIntervalSince(SKPiyasaBicim.tarih(t.at) ?? Date())))
                                .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                                .fixedSize(horizontal: true, vertical: false).frame(minWidth: normalizeWidth(40), alignment: .leading)
                            SKIslemTuruRozeti(kind: t.kind, mine: t.mine)
                            Spacer(minLength: 0)
                            Text(verbatim: (t.side == "buy" ? SKPiyasaMetin.t("sk.m3.piyasa.emir.al", "BUY") : SKPiyasaMetin.t("sk.m3.piyasa.emir.sat", "SELL")) + " " + SKStrikeBicim.dolar(t.quoteUsd, dil: AppLocale.paraDili))
                                .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(t.side == "buy" ? Color.rdlVeri : Color.rdlZarar).skTekSatir()
                        }
                    }
                }
            }
        }
    }

    private func sutun(_ anahtar: String, _ varsayilan: String, _ deger: String, bilgi: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: normalize(2)) {
            SKYuzeyEtiketi(metin: varsayilan, dilAnahtari: anahtar, bilgi: bilgi)
            Text(verbatim: deger).rdlYazi(.satirMetni).fontWeight(.bold).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// İşlem türü rozeti (prototip `KIND`): DEV · RUG · YOU · pozisyon · likidasyon.
private struct SKIslemTuruRozeti: View {
    let kind: String
    let mine: Bool

    var body: some View {
        if mine {
            SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.sen", "YOU"), renk: .rdlVurgu, bicim: .dolgu)
        } else {
            switch kind {
            case "dev": SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.islem.dev", "DEV"), renk: .rdlAmber, bicim: .ciplak)
            case "rug": SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.islem.rug", "RUG"), renk: .rdlZarar, bicim: .dolgu, murekkep: .rdlZemin)
            case "liquidation": SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.likide", "LIQUIDATED"), renk: .rdlZarar, bicim: .ciplak)
            case "position-open", "position-close": SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.islem.pozisyon", "POSITION"), renk: .rdlSoluk, bicim: .ciplak)
            default: SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.islem.anonim", "ANON"), renk: .rdlSoluk, bicim: .ciplak)
            }
        }
    }
}
