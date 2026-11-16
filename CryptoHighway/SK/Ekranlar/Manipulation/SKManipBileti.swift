//
//  SKManipBileti.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · Manipulation bileti + pozisyonlar (I4-B)
//
//  Bilet (prototip `Ticket`): LONG / SHORT · teminat çipleri · TEK birincil
//  tuş. Kaldıraç, gold bedeli ve likidasyon SUNUCUNUN kuralıdır; açılan
//  pozisyonda gösterilir, istemcide önizleme HESAPLANMAZ (para matematiği
//  istemcide yok). Short: sunucu 409 `SHORT_NOT_AVAILABLE` → bir satır.
//
//  Pozisyonlar (prototip `PositionsCard`): seçili enstrümandaki açık pozisyon
//  (mark, gerçekleşmemiş) + kapanmış son dördü; Close ikincil tuş.
//

import SwiftUI

struct SKManipBileti: View {
    @Bindable var model: SKManipModeli
    let enstruman: SKEnstrumanDTO

    private var acilabilir: Bool { kapaliSebebi == nil }
    /// Kapı konuşur: pozisyon zaten açık ya da token süresi dolmuş.
    private var kapaliSebebi: String? {
        if model.benim?.position != nil { return SKPiyasaHatasi.pozisyonAcik.metin }
        if enstruman.durum == "expired" { return SKPiyasaHatasi.lansmanBitti.metin }
        return nil
    }

    var body: some View {
        SKYuzeyKarti(baslik: "MARKET ORDER", dilAnahtari: "sk.m3.piyasa.bilet", bilgi: "manip.position",
                     rozet: SKRozet(metin: SKPiyasaBicim.ticker(enstruman.ticker), renk: .rdlSoluk, bicim: .ciplak)) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(spacing: normalizeWidth(8)) {
                    SKManipTarafTusu(long: true, secili: model.long) { model.long = true }
                    SKManipTarafTusu(long: false, secili: model.long == false) { model.long = false }
                }
                SKYuzeyEtiketi(metin: "MARGIN", dilAnahtari: "sk.m3.piyasa.teminat")
                HStack(spacing: normalizeWidth(6)) {
                    ForEach(SKManipModeli.teminatlar, id: \.self) { t in
                        SKSecimCipi(metin: SKStrikeBicim.dolar(Double(t), dil: AppLocale.paraDili), secili: model.teminat == t) { model.teminat = t }
                    }
                }
                // HATA YERİNDE: yalnız bu tuşun reddi (CLOSE / limit / ✕ kendi tuşunda).
                SKPiyasaHataSatiri(metin: model.hataMetni(.piyasa))
                SKPiyasaBirincilTus(metin: (model.long ? SKPiyasaMetin.t("sk.m3.piyasa.bilet.longAc", "OPEN LONG")
                                                       : SKPiyasaMetin.t("sk.m3.piyasa.bilet.shortAc", "OPEN SHORT"))
                                    + " · " + SKStrikeBicim.dolar(Double(model.teminat), dil: AppLocale.paraDili),
                                    acik: acilabilir, sebep: kapaliSebebi, yukleniyor: model.yukleniyor) {
                    Task { await model.pozisyonAc() }
                }
            }
        }
    }
}

/// ↑ LONG (kâr rengi) / ↓ SHORT (zarar rengi) — prototipin iki tuşu.
private struct SKManipTarafTusu: View {
    let long: Bool
    let secili: Bool
    let sec: () -> Void

    var body: some View {
        let renk: Color = long ? .rdlVeri : .rdlZarar
        let kose = RoundedRectangle(cornerRadius: normalize(RDLOlcu.dugmeKosesi))
        Button {
            SFXManager.shared.haptic(.medium)
            sec()
        } label: {
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: long ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill")
                    .font(.system(.caption).weight(.bold)).accessibilityHidden(true)
                Text(long ? SKPiyasaMetin.t("sk.m3.piyasa.bilet.long", "LONG") : SKPiyasaMetin.t("sk.m3.piyasa.bilet.short", "SHORT"))
                    .rdlYazi(.tus).skTekSatir()
            }
            .foregroundStyle(renk)
            .rdlTusIcBoslugu(.tus)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(secili ? renk.opacity(0.15) : Color.rdlGirdi, in: kose)
            .overlay(kose.stroke(renk, lineWidth: 2))
            .contentShape(kose)
        }
        .buttonStyle(.plain)
        .compositingGroup()
        .opacity(secili ? 1 : 0.6)
        .accessibilityAddTraits(secili ? .isSelected : [])
    }
}

// MARK: - Pozisyonlar

struct SKManipPozisyonlarKarti: View {
    @Bindable var model: SKManipModeli

    private var acikOlanlar: [SKManipPozisyonDTO] { model.pozisyonlar.filter(\.acik) }
    private var kapananlar: [SKManipPozisyonDTO] { Array(model.pozisyonlar.filter { !$0.acik }.prefix(4)) }

    var body: some View {
        SKYuzeyKarti(baslik: "YOUR POSITIONS", dilAnahtari: "sk.m3.piyasa.pozisyonlar", bilgi: "manip.position") {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                if acikOlanlar.isEmpty {
                    SKYuzeyDurumu(metin: SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.yok", "NO OPEN POSITION"))
                }
                ForEach(acikOlanlar) { p in
                    SKManipPozisyonSatiri(p: p, ticker: model.enstrumanlar.first { $0.id == p.instrument }?.ticker ?? "",
                                          yukleniyor: model.yukleniyor, hata: model.hataMetni(.kapat(p.id))) {
                        Task { await model.pozisyonKapat(p.id) }
                    }
                }
                if !kapananlar.isEmpty {
                    Divider().overlay(Color.rdlCizgi)
                    ForEach(kapananlar) { p in
                        HStack(spacing: normalizeWidth(6)) {
                            Text(verbatim: kapanisEtiketi(p)
                                 + " · " + (p.side == "long" ? SKPiyasaMetin.t("sk.m3.piyasa.bilet.long", "LONG") : SKPiyasaMetin.t("sk.m3.piyasa.bilet.short", "SHORT"))
                                 + " " + SKPiyasaBicim.ticker(model.enstrumanlar.first { $0.id == p.instrument }?.ticker ?? ""))
                                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            Spacer(minLength: normalizeWidth(6))
                            // X352: kapanış kârı gelmediyse «—» soluk (eskiden `?? 0` «$0.00» basıyordu).
                            Text(verbatim: p.pnlUsd.map { SKStrikeBicim.isaretliDolar($0, dil: AppLocale.paraDili) } ?? "—")
                                .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(p.pnlUsd.map { skPiyasaRengi($0) } ?? Color.rdlSoluk).skTekSatir()
                        }
                    }
                }
            }
        }
    }

    /// Kapanış etiketi. Sunucunun kapattığı pozisyonun (`trial-ended` ·
    /// `legend-lost`) adı komşu CLOSED / LIQUIDATED gibi Server m3 anahtarından
    /// gelir (Blok 87: `piyasa.pozisyon.denemeBitti` · `.klavyeKaybedildi`,
    /// Server'ın büyüttüğü hâliyle; prototip "TRIAL ENDED"; taht kaybı Server
    /// Blok 83, KARAR 75 b).
    private func kapanisEtiketi(_ p: SKManipPozisyonDTO) -> String {
        if p.status == "LIQUIDATED" { return SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.likide", "LIQUIDATED") }
        switch p.sunucuSebebi {
        case .trialEnded?: return SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.denemeBitti", "TRIAL ENDED")
        case .legendLost?: return SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.klavyeKaybedildi", "KEYBOARD LOST")
        default: return SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.kapandi", "CLOSED")
        }
    }
}

private struct SKManipPozisyonSatiri: View {
    let p: SKManipPozisyonDTO
    let ticker: String
    let yukleniyor: Bool
    /// Bu satırın CLOSE reddi (başka satırınki burada görünmez).
    let hata: String?
    let kapat: () -> Void

    var body: some View {
        let pnl = p.unrealizedUsd   // X352: gelmediyse `nil` → «—» soluk (eskiden `?? 0` «$0.00» basıyordu)
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: (p.side == "long" ? SKPiyasaMetin.t("sk.m3.piyasa.bilet.long", "LONG") : SKPiyasaMetin.t("sk.m3.piyasa.bilet.short", "SHORT")) + " " + SKPiyasaBicim.ticker(ticker))
                    .rdlYazi(.kartBasligi).foregroundStyle(p.side == "long" ? Color.rdlVeri : Color.rdlZarar).skTekSatir()
                RDLCarpanliMetin(SKSayi.kaldirac(p.leverage, dil: AppLocale.paraDili) + " · " + SKStrikeBicim.dolar(p.marginUsd, dil: AppLocale.paraDili))
                    .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: pnl.map { SKStrikeBicim.isaretliDolar($0, dil: AppLocale.paraDili) } ?? "—")
                    .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(pnl.map { skPiyasaRengi($0) } ?? Color.rdlSoluk).skTekSatir()
            }
            // Kaldıracın geldiği klavye — terminal pozisyon kartıyla aynı rol
            // (Server Blok 73 `keyboard`; yoksa ad yok, uydurulmaz).
            if let kb = p.keyboard {
                Text(verbatim: kb.name)
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
            SKPiyasaSatiri(etiket: SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.giris", "ENTRY"), deger: SKPiyasaBicim.dolarFiyat(p.entry, dil: AppLocale.paraDili))
            SKPiyasaSatiri(etiket: SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.mark", "MARK"), deger: p.markPrice.map { SKPiyasaBicim.dolarFiyat($0, dil: AppLocale.paraDili) } ?? "—")
            SKPiyasaSatiri(etiket: SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.liq", "LIQUIDATION"), deger: SKPiyasaBicim.dolarFiyat(p.liq, dil: AppLocale.paraDili), renk: .rdlZarar)
            SKPiyasaSatiri(etiket: SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.bedel", "COST"),
                           deger: SKSayi.sayi(p.gold, hane: 0...2, dil: AppLocale.paraDili) + " " + AppLocale.t("sk.birim.gold", value: "gold"))
            SKPiyasaHataSatiri(metin: hata)
            SKPiyasaIkincilTus(metin: SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.kapat", "CLOSE"), yukleniyor: yukleniyor, bas: kapat)
        }
        .padding(normalize(8))
        .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)).stroke(Color.rdlCizgi, lineWidth: 1))
    }
}
