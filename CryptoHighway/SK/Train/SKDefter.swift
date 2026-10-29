//
//  SKDefter.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · defter: turlar + dolumlar + funding (TI-2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Seferin akan defteri (KARAR 2: defter = turların listesi), en yeni tur
//  üstte. Her tur bir satır: `TUR n` · sembol · aralık · durum · net. Altında
//  satırın kanıtı: dolumlar (yön · fiyat · adet · ücret, `kaynak` sunucunun
//  söylediği) ve P08 perp turunda funding satırları.
//
//  ═══ FUNDING SATIRI (KARAR 41 · plan E3g) ═════════════════════════════════
//  Funding bir DOLUM DEĞİLDİR ve ücret DEĞİLDİR: ayrı satır türü, kendi
//  sözüyle. Kaynak `sonuc.funding.satirlar[{anMs, oran, tutarP1x, …}]`;
//  tutar ve işaret sunucudan (istemci oran × nominal HESAPLAMAZ).
//  Sözü: `sk.train.etiket.funding` (Server `train` grubu, ayna) — EN
//    FUNDING · TR FONLAMA (KARAR 49); TEK yer `SKFundingSatiri.etiket`
//    (defter satırı ve karne aynı sözü okur).
//
//  ═══ PERF ═════════════════════════════════════════════════════════════════
//  Satırlar `LazyVStack`; gölge yok; saat yok (geri sayım `SKTurDurumu`nda).
//

import SwiftUI

struct SKDefter: View {
    let turlar: [SKTrainTurDTO]

    var body: some View {
        SKYuzeyKarti(baslik: "LEDGER", dilAnahtari: "sk.train.etiket.defter", bilgi: "train.lesson") {
            if turlar.isEmpty {
                SKYuzeyDurumu(metin: SKM3KokDurumu.bos.metin)
            } else {
                let sirali = turlar.sorted { $0.sira > $1.sira }
                LazyVStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    ForEach(sirali) { tur in
                        SKDefterTuru(tur: tur)
                        if tur.id != sirali.last?.id {
                            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                        }
                    }
                }
            }
        }
    }
}

/// Defterin bir turu: başlık satırı + kanıt satırları.
private struct SKDefterTuru: View {
    let tur: SKTrainTurDTO

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: AppLocale.t("sk.train.etiket.tur", value: "ROUND") + " \(tur.sira)")
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Text(verbatim: tur.sembol + " · " + SKTrainZaman.aralik(tur.aralik))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                Spacer(minLength: 0)
                if let net = tur.netP1x {
                    Text(verbatim: SKTrainPara.pnl(net))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(SKTrainPara.renk(net))
                        .skTekSatir()
                }
                SKRozet(metin: tur.durum.metin, renk: tur.durum.renk, bicim: .cerceve)
            }
            if let p01 = SKP01DefterSatiri(sonuc: tur.sonuc) {
                p01
            }
            ForEach(Array(tur.dolumlar.enumerated()), id: \.offset) { _, d in
                SKDolumSatiri(dolum: d)
            }
            ForEach(Array(fundingSatirlari.enumerated()), id: \.offset) { _, f in
                SKFundingSatiri(satir: f)
            }
        }
    }

    private var fundingSatirlari: [[String: SKHamJSON]] {
        (tur.sonuc?["funding"]?["satirlar"].dizi ?? []).compactMap(\.nesneDegeri)
    }
}

/// P01 kapanan turun pilot defter sütunları (P01-T024:694–697): TP/SL katları · R:R · TP/SL · ATR.
/// Hepsi sunucunun `sonuc`u (`a b rrG res atr`); istemci oran kurmaz.
private struct SKP01DefterSatiri: View {
    let a: Double, b: Double, rr: Double, res: String, atr: Double

    init?(sonuc: [String: SKHamJSON]?) {
        guard let s = sonuc, s["ders"]?.metinDegeri == "P01",
              let a = s["a"]?.sayi, let b = s["b"]?.sayi, let rr = s["rrG"]?.sayi,
              let res = s["res"]?.metinDegeri, let atr = s["atr"]?.sayi else { return nil }
        (self.a, self.b, self.rr, self.res, self.atr) = (a, b, rr, res, atr)
    }

    var body: some View {
        let dil = AppLocale.paraDili
        HStack(spacing: normalizeWidth(8)) {
            Text(verbatim: "TP/SL " + SKSayi.sayi(a, hane: 2, dil: dil) + "/" + SKSayi.sayi(b, hane: 2, dil: dil))
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlMetin)
                .skTekSatir()
            Text(verbatim: "R:R " + SKSayi.sayi(rr, hane: 2, dil: dil))
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlMetin)
                .skTekSatir()
            Text(verbatim: res)
                .rdlYazi(.satirMetni)
                .foregroundStyle(res == "TP" ? Color.rdlVurgu : Color.rdlZarar)
                .skTekSatir()
            Spacer(minLength: 0)
            Text(verbatim: "ATR $" + SKSayi.sayi(atr, hane: 0, dil: dil)) // pilot `CK.fmt(r.atr,0)`
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlVeri)
                .skTekSatir()
        }
    }
}

/// Dolum: `BUY · $81,108.11 × 0.0123 · FEE · $0.10`.
private struct SKDolumSatiri: View {
    let dolum: SKTrainDolumDTO

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(verbatim: yon)
                .rdlYazi(.satirMetni)
                .foregroundStyle(dolum.yon == .alis ? Color.rdlVeri : Color.rdlZarar)
                .skTekSatir()
            Text(verbatim: fiyat + " × " + adet)
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlMetin)
                .skTekSatir()
            Spacer(minLength: 0)
            Text(verbatim: String(format: AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@"), SKTrainPara.metin(dolum.ucretP1x)))
                .rdlYazi(.etiket)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }

    private var yon: String {
        dolum.yon == .alis
            ? AppLocale.t("sk.m3.piyasa.emir.al", value: "BUY")
            : AppLocale.t("sk.m3.piyasa.emir.sat", value: "SELL")
    }

    /// Dec(36,6) dize → piyasa fiyatı biçimi (`fiyatBasamagi`); biçimsizse ham dize.
    private var fiyat: String {
        guard let p = Double(dolum.fiyat), p.isFinite else { return dolum.fiyat }
        return SKSanalDolar.fiyat(p, dil: AppLocale.paraDili)
    }

    private var adet: String { dolum.adetMetni }
}

extension SKTrainDolumDTO {
    /// Adet dizesi float'a uğramaz; yalnız ayraç dile göre (KARAR 52 i). Defter ve tur kartlarının BÜYÜKLÜK satırı
    /// aynı biçimi okur (Blok 534-f: tur kartı ham dizeyi basıyordu, TR «0.224915»).
    var adetMetni: String {
        guard let d = SKCoinPara.ondalik(adet) else { return adet }
        return SKCoinPara.adetMetni(d, dil: AppLocale.paraDili)
    }
}

/// P08 funding satırı — ücret değil, dolum değil (KARAR 41).
struct SKFundingSatiri: View {
    /// KARAR 49: EN FUNDING · TR FONLAMA (Server `train.etiket.funding`).
    static var etiket: String { AppLocale.t("sk.train.etiket.funding", value: "FUNDING") }

    let satir: [String: SKHamJSON]

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(verbatim: Self.etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            if let an = anMetni {
                Text(verbatim: an)
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            if let oran = satir["oran"]?.sayi {
                Text(verbatim: SKSanalDolar.yuzde(oran * 100, dil: AppLocale.paraDili))
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            Spacer(minLength: 0)
            if let tutar = satir.p1x("tutarP1x") {
                Text(verbatim: SKTrainPara.pnl(tutar))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(SKTrainPara.renk(tutar))
                    .skTekSatir()
            }
        }
    }

    /// Funding anı (UTC saat:dakika) — sunucunun `anMs`i.
    private var anMetni: String? {
        guard let ms = satir["anMs"]?.sayi, ms.isFinite else { return nil }
        return SKM3Istemci.utc(Date(timeIntervalSince1970: ms / 1000)) + " UTC"
    }
}
