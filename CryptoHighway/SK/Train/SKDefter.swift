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
    /// P05 `time` nedeninin süresi — ders sabiti `ROUND_MS`, pilot `mmss(ROUND_MS)` biçiminde (P05-T030:625);
    /// sabit yoksa `nil` → «time» nedeni çizilmez (uydurma süre yok).
    var turSuresi: String? = nil
    /// P05 kaçırılan tur `expired` nedeninin süresi — ders sabiti `FLAG_MS`, pilot `mmss(FLAG_MS)` (P05-T030:625);
    /// sabit yoksa `nil` → «expired» nedeni çizilmez.
    var kararSuresi: String? = nil

    var body: some View {
        SKYuzeyKarti(baslik: "LEDGER", dilAnahtari: "sk.train.etiket.defter", bilgi: "train.lesson") {
            if turlar.isEmpty {
                SKYuzeyDurumu(metin: SKM3KokDurumu.bos.metin)
            } else {
                let sirali = turlar.sorted { $0.sira > $1.sira }
                LazyVStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    ForEach(sirali) { tur in
                        SKDefterTuru(tur: tur, turSuresi: turSuresi, kararSuresi: kararSuresi)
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
    let turSuresi: String?
    let kararSuresi: String?

    var body: some View {
        let rozet = SKDefterTurRozeti(tur: tur)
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
                SKRozet(metin: rozet.metin, renk: rozet.renk, bicim: .cerceve)
            }
            if let p01 = SKP01DefterSatiri(sonuc: tur.sonuc) {
                p01
            }
            if let p05 = SKP05DefterSatiri(sonuc: tur.sonuc, turSuresi: turSuresi) {
                p05
            }
            if let kacan = SKP05KacirmaSatiri(sonuc: tur.sonuc, kararSuresi: kararSuresi, kacirma: rozet.kacirma) {
                kacan
            }
            if tur.kalip == .sinyalSeferi, let p02 = SKP02DefterSatiri(sonuc: tur.sonuc) {
                p02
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

/// Defter tur başlığı rozeti — her ders KENDİ pilotunun tur başına sonuç rozeti baytını alır (Blok 534-d5 Z; rol
/// kuralı: aynı rol, her ders kendi pilot baytı). Ders kapısı tablosu (DURUM 534-d5):
///  · P05 kapanış kartı başı (P05-T030:635): `enter` → net ≥ 0 GREEN/YEŞİL (`up`) · net < 0 RED/KIRMIZI (`dn`);
///    `pass` → LET GO/BIRAKTIN (soluk); `missed` → NO DECISION/KARAR YOK (soluk). Net = sunucunun `netP1x`i (pilot `r.pnl`
///    = `h.net`, :348); işaret istemcide hesaplanmaz, okunur.
///  · P01 tur bileti rozeti (P01-T024:667): kapanan tur `{res} HIT`/`{res} GELDİ`, TP `up` · SL `dn` (`res` sunucunun).
///  · P02 ve öbür dersler: pilotta tur başına sonuç rozeti yok (P02-T022:711-718 defter satırı rozetsiz) → durum rozeti.
///  · Açık/bekleyen/VOID tur her derste durum rozeti (pilot :635 yalnız biten turu çizer).
/// Kaçırma türü (KARAR 42 d, `KACIRILDI_HATA/GECERLI`) P05 pilotunda yok ama ürün kararı: eksiltme yasak → P05 kaçırılan
/// turda ikinci rozet olarak kalır; başlık tek satıra sığmadığı (sembol + aralık kesiliyordu, kare 534d5 v1) için okun
/// satırında, okun yanında çizilir.
struct SKDefterTurRozeti {
    let metin: String
    let renk: Color
    let kacirma: (metin: String, renk: Color)?

    init(tur: SKTrainTurDTO) {
        let s = tur.sonuc
        let ders = s?["ders"]?.metinDegeri
        if ders == "P05", let mode = s?["mode"]?.metinDegeri {
            if mode == "enter", tur.durum == .kapandi, let net = tur.netP1x {
                if net >= 0 {
                    (metin, renk) = (AppLocale.t("sk.train.p05.yesil", value: "GREEN"), Color.rdlVeri)
                } else {
                    (metin, renk) = (AppLocale.t("sk.train.p05.kirmizi", value: "RED"), Color.rdlZarar)
                }
                kacirma = nil
                return
            }
            if mode == "pass", tur.durum == .kapandi {
                (metin, renk) = (AppLocale.t("sk.train.p05.biraktin", value: "let go").buyukHarf(.dil), Color.rdlSoluk)
                kacirma = nil
                return
            }
            if mode == "missed", tur.durum == .kacirildiHata || tur.durum == .kacirildiGecerli {
                (metin, renk) = (AppLocale.t("sk.train.p05.kararYok", value: "NO DECISION"), Color.rdlSoluk)
                kacirma = (tur.durum.metin, tur.durum.renk)
                return
            }
        }
        if ders == "P01", tur.durum == .kapandi, let res = s?["res"]?.metinDegeri, res == "TP" || res == "SL" {
            metin = String(format: AppLocale.t("sk.train.p01.vurdu", value: "%@ HIT"), res)
            renk = res == "TP" ? Color.rdlVeri : Color.rdlZarar
            kacirma = nil
            return
        }
        (metin, renk) = (tur.durum.metin, tur.durum.renk)
        kacirma = nil
    }
}

/// P01 kapanan turun pilot defter sütunları (P01-T024:694–697): TP/SL katları · R:R · TP/SL · ATR · SÜRE.
/// Hepsi sunucunun `sonuc`u (`a b rrG res atr sureS`); istemci oran kurmaz, süre farkı almaz (Blok 534-d3 K2:
/// pilot `mmss(r.t1-r.t0)`, Server `sureS`; alanı olmayan eski tur «—»).
private struct SKP01DefterSatiri: View {
    let a: Double, b: Double, rr: Double, res: String, atr: Double, sureS: Double?

    init?(sonuc: [String: SKHamJSON]?) {
        guard let s = sonuc, s["ders"]?.metinDegeri == "P01",
              let a = s["a"]?.sayi, let b = s["b"]?.sayi, let rr = s["rrG"]?.sayi,
              let res = s["res"]?.metinDegeri, let atr = s["atr"]?.sayi else { return nil }
        (self.a, self.b, self.rr, self.res, self.atr) = (a, b, rr, res, atr)
        sureS = s["sureS"]?.sayi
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
            Text(verbatim: AppLocale.t("sk.train.p01.sure", value: "TIME") + " " + (sureS.map(SKM3Bicim.gecen) ?? "—")) // pilot `satir r soluk`
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }
}

/// P05 kapanan turun pilot defter sütunları (P05-T030:663–664): GECİKME · % · STOP · ATR · NET R
/// (bırakılan turda «bıraktın» + BIRAKTIKTAN SONRA en çok · son, :652) + kapanış kartının mum sayısı
/// (:647 `delayC` mum) ve İŞARET ÖTESİ (`pastATR`, dersin ölçüsü; Blok 534-d2). Değer rengi karnedeki ORT. İŞARET
/// ÖTESİ ile aynı `veri` (pilot :703 `dd.veri`; pilot kovalamayı hiçbir yerde amber boyamaz).
/// Blok 534-d3 (orkestra K2 — tur başına görünüm pilotun tur başına çizdiği alanı çizer): yön oku (:635/:664
/// `oklar(r.dir)`), kapanış kartı nedeni (:625 `sebep(r)`, kart başı etiketi) ve BAŞA BAŞ HAREKETİ (:651, yalnız `enter`).
/// Hepsi sunucunun `sonuc`u (`p05Kaydi` + kapanış); istemci hesaplamaz. Kaçırılan tur pilotta
/// deftere girmez (:660) — durum rozeti söyler; nedeni `SKP05KacirmaSatiri` (Blok 534-d4 K2-1).
private struct SKP05DefterSatiri: View {
    let delayS: Double, delayC: Int, pct: Double?, stopATR: Double, pastATR: Double, atr: Double
    /// Sunucunun `dir` (1 / −1) · `reason` (target · stop · time) · `basaBas` {d, p, x} (yalnız `enter`).
    let long: Bool, neden: String?, basaBas: (d: Double, p: Double, x: Double?)?
    /// `enter` → R (Server `risk > 0 ? net/risk : null` → yoksa «—», satır düşmez); `pass` → bırakıştan
    /// sonraki en iyi / son ATR katı.
    let birakti: Bool, R: Double?, after: Double?, endATR: Double?

    init?(sonuc: [String: SKHamJSON]?, turSuresi: String?) {
        guard let s = sonuc, s["ders"]?.metinDegeri == "P05", let mode = s["mode"]?.metinDegeri,
              mode == "enter" || mode == "pass",
              let delayS = s["delayS"]?.sayi, let delayC = s["delayC"]?.sayi, let stopATR = s["stopATR"]?.sayi,
              let pastATR = s["pastATR"]?.sayi, let atr = s["atr"]?.sayi, let dir = s["dir"]?.sayi else { return nil }
        (self.delayS, self.delayC, self.stopATR, self.pastATR, self.atr) = (delayS, Int(delayC), stopATR, pastATR, atr)
        long = dir > 0
        neden = Self.nedenMetni(s["reason"]?.metinDegeri, turSuresi: turSuresi)
        if mode == "enter", let bd = s["basaBas"]?["d"].sayi, let bp = s["basaBas"]?["p"].sayi {
            basaBas = (bd, bp, s["basaBas"]?["x"].sayi)
        } else {
            basaBas = nil
        }
        pct = s["pct"]?.sayi
        birakti = mode == "pass"
        R = mode == "enter" ? s["R"]?.sayi : nil
        (after, endATR) = mode == "pass" ? (s["after"]?.sayi, s["endATR"]?.sayi) : (nil, nil)
    }

    var body: some View {
        let dil = AppLocale.paraDili
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: long ? "▲" : "▼") // pilot `oklar(r.dir)` (:358), sembolün yanında düz metin
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Text(verbatim: AppLocale.t("sk.train.p05.gecikmeKisa", value: "DELAY") + " " + SKM3Bicim.gecen(delayS))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                // Onay 163 EN DÜZELT (Blok 534-d3): sayı anahtarın içinde, stringsdict one/other («1 candle» · «0 candles»).
                // Blok 534-d4 R1: pilot :647 `<dd>${mmss} · ${delayC} candles</dd>` gövde rengi (sınıf yok) — GECİK. ile aynı.
                Text(verbatim: AppLocale.plural("sk.train.p05.mum", SKSayi.sayi(Double(delayC), hane: 0, dil: dil), delayC))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Text(verbatim: pctMetni(dil))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlVeri)
                    .skTekSatir()
                Text(verbatim: "STOP " + SKSayi.carpan(stopATR, dil: dil, hane: 1...1))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Text(verbatim: "ATR $" + SKSayi.sayi(atr, hane: atr >= 100 ? 0 : 2, dil: dil)) // pilot `atrUsd`
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlVeri)
                    .skTekSatir()
                Spacer(minLength: 0)
                if birakti {
                    Text(verbatim: AppLocale.t("sk.train.p05.biraktin", value: "let go"))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                } else {
                    Text(verbatim: R.map { SKSayi.sayi($0, hane: 2...2, dil: dil, isaretli: true) + "R" } ?? "—")
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(R.map(skParaYonRengi) ?? Color.rdlSoluk)
                        .skTekSatir()
                }
            }
            if let neden {
                SKP05NedenSatiri(metin: neden)
            }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p05.isaretOtesi", value: "PAST FLAG"),
                             deger: SKSayi.carpan(pastATR, dil: dil, hane: 1...1) + " ATR", degerRengi: .rdlVeri)
            if let b = basaBas {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.karne.basaBas", value: "Break-even move").buyukHarf(.dil),
                                 deger: SKTrainPlanSatirlari.basaBasMetni(b), degerRengi: .rdlVeri)
            }
            if let a = after, let e = endATR {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p05.birakSonrasi", value: "AFTER YOU LET GO"),
                                 deger: AppLocale.t("sk.train.p05.enCok", value: "max") + " " + SKSayi.sayi(a, hane: 2, dil: dil)
                                     + " · " + AppLocale.t("sk.train.p05.son", value: "end") + " "
                                     + SKSayi.carpan(e, dil: dil, hane: 2...2) + " ATR")
            }
        }
    }

    /// Pilot `sebep(r)` (P05-T030:625) — sunucunun `reason`ı; `time` süresi ders sabiti ROUND_MS, `expired` süresi
    /// FLAG_MS (yoksa satır yok). Sunucunun P05 `reason` kümesi: kapanan tur `'target' | 'stop' | 'time'`
    /// (`tp-sl-tur.ts` `reason =`), kaçırılan tur `'back' | 'expired'` (`kacirildi(alt)`); ham değer ekrana basılmaz.
    /// `value:` yedekleri katalog baytı (EN, küçük); büyütme rolün işi (pilot `.lab` uppercase).
    private enum Neden: String { case target, stop, time, back, expired }

    static func nedenMetni(_ reason: String?, turSuresi: String?, kararSuresi: String? = nil) -> String? {
        switch reason.flatMap(Neden.init(rawValue:)) {
        case .target: return AppLocale.t("sk.train.p05.sebep.target", value: "target 1:1").buyukHarf(.dil)
        case .stop: return AppLocale.t("sk.train.p05.sebep.stop", value: "stop · back at start").buyukHarf(.dil)
        case .time:
            guard let turSuresi else { return nil }
            return String(format: AppLocale.t("sk.train.p05.sebep.time", value: "time %@"), turSuresi).buyukHarf(.dil)
        case .back: return AppLocale.t("sk.train.p05.sebep.back", value: "back at start").buyukHarf(.dil)
        case .expired:
            guard let kararSuresi else { return nil }
            return String(format: AppLocale.t("sk.train.p05.sebep.expired", value: "no decision in %@"), kararSuresi).buyukHarf(.dil)
        case nil: return nil
        }
    }

    /// Pilot `Math.round(r.pct)` — biçim (0 hane), hesap değil; `null` → «—».
    private func pctMetni(_ dil: SKParaDili) -> String {
        guard let p = pct else { return "—" }
        let g = SKSayi.sayi(p, hane: 0, dil: dil)
        return dil == .tr ? "%" + g : g + "%"
    }
}

/// P05 kapanış kartı başının nedeni (P05-T030:635 `<span class="lab" style="margin-left:auto">${sebep(r)}</span>`):
/// etiket ailesi, büyük harf, soluk, sağa yaslı. Kapanan ve kaçırılan tur aynı rolü aynı bileşenle çizer.
private struct SKP05NedenSatiri: View {
    let metin: String

    var body: some View {
        HStack {
            Spacer(minLength: 0)
            Text(verbatim: metin) // pilot kart başı `.lab` (büyük harf, soluk)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }
}

/// Kaçırılan P05 turu (`mode == "missed"`, Blok 534-d4 K2-1 ← iniş denetimi 534-d3): pilot defteri bu turu süzer
/// (:660, sütunlar yok), kapanış kartı ise başında NO DECISION rozeti + nedeni çizer (:635 `sebep(r)`; :625
/// `back` «başa döndü» · `expired` «mmss(FLAG_MS) içinde karar yok»; `close('missed', …)` :391-392). iOS'ta rozet tur
/// başlığında (KAÇIRILDI), neden bu satırda; sunucunun `reason`ı (`tp-sl-tur.ts` `kacirildi(alt)`).
private struct SKP05KacirmaSatiri: View {
    let neden: String?
    /// Blok 534-d5 C1: pilot :635 kart başı her modda `${NM[r.sym]} ${oklar(r.dir)}` — kaçırılan turda da yön oku
    /// (Server `kacirildi` `p05Kaydi(…)` `dir` yollar). Sembol tur başlığında; ok bu satırın başında, kapanan tur
    /// satırıyla aynı rol (`satirMetni`, gövde rengi).
    let long: Bool
    /// Kaçırma türü rozeti (KARAR 42 d; `SKDefterTurRozeti.kacirma`) — okun yanında.
    let kacirma: (metin: String, renk: Color)?

    init?(sonuc: [String: SKHamJSON]?, kararSuresi: String?, kacirma: (metin: String, renk: Color)?) {
        guard let s = sonuc, s["ders"]?.metinDegeri == "P05", s["mode"]?.metinDegeri == "missed",
              let dir = s["dir"]?.sayi else { return nil }
        long = dir > 0
        self.kacirma = kacirma
        neden = SKP05DefterSatiri.nedenMetni(s["reason"]?.metinDegeri, turSuresi: nil, kararSuresi: kararSuresi)
    }

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(verbatim: long ? "▲" : "▼") // pilot `oklar(r.dir)` (:358 · :635)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .skTekSatir()
            if let k = kacirma {
                SKRozet(metin: k.metin, renk: k.renk, bicim: .cerceve)
            }
            if let neden {
                SKP05NedenSatiri(metin: neden)
            } else {
                Spacer(minLength: 0)
            }
        }
    }
}

/// P02 kapanan işlemin pilot defter satırı (P02-T022:711–718): yön · risk % · ATR $ · neden + başa baş
/// ($ · % · ATR). Hepsi sunucunun `sonuc`u (`yon riskYuzde atr neden netP1x basaBas{hareket,yuzde,atrKati}`).
/// Neden rengi pilot gibi K/Z işaretinden (`CK.cls(x.pnl)` P02-T022:716), nedenden değil.
private struct SKP02DefterSatiri: View {
    let yon: String, riskYuzde: Double, atr: Double, neden: String, netP1x: Int
    let basaBas: (d: Double, p: Double, x: Double?)

    init?(sonuc: [String: SKHamJSON]?) {
        guard let s = sonuc, let yon = s["yon"]?.metinDegeri, let risk = s["riskYuzde"]?.sayi,
              let atr = s["atr"]?.sayi, let neden = s["neden"]?.metinDegeri, let net = s["netP1x"]?.sayi,
              let bd = s["basaBas"]?["hareket"].sayi, let bp = s["basaBas"]?["yuzde"].sayi else { return nil }
        (self.yon, self.riskYuzde, self.atr, self.neden, self.netP1x) = (yon, risk, atr, neden, Int(net))
        basaBas = (bd, bp, s["basaBas"]?["atrKati"].sayi)
    }

    var body: some View {
        let dil = AppLocale.paraDili
        let long = yon == "LONG"
        let g = SKSayi.sayi(riskYuzde, hane: 1, dil: dil)
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: long ? AppLocale.t("sk.terminal.long", value: "LONG") : AppLocale.t("sk.terminal.short", value: "SHORT"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(long ? Color.rdlVeri : Color.rdlZarar)
                    .skTekSatir()
                Text(verbatim: dil == .tr ? "%" + g : g + "%")
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Text(verbatim: "ATR $" + SKSayi.sayi(atr, hane: 0, dil: dil)) // pilot `CK.fmt(x.atr,0)`
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlVeri)
                    .skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: neden)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(SKTrainPara.renk(netP1x))
                    .skTekSatir()
            }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.karne.basaBas", value: "Break-even move").buyukHarf(.dil),
                             deger: SKTrainPlanSatirlari.basaBasMetni(basaBas), degerRengi: .rdlVeri)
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
