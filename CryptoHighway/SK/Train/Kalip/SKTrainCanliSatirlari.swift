//
//  SKTrainCanliSatirlari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · canlı görünür-durum satırları (Blok 534-c)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Server 533 `gorunurDurum` canlı alanlarının ortak satırları (P01 · P02 ·
//  P05 aynı rolü taşır, tek ev):
//   · CANLI SONUÇ — açık pozisyonun son taze fiyatla brüt · ücret · net
//     (P05'te R). Pilot P01-T024:133 «LIVE RESULT».
//   · PLAN — RİSK : ÖDÜL (brüt) · R:R · NET · BAŞA BAŞ HAREKETİ ($ · % · ATR).
//     Pilot P01-T024:96/101/126.
//   · GİRİŞ GECİKMESİ — P05 işaret penceresinde «şimdi girersen»: işarette
//     stop · şimdi stop (kovalama → amber) · şimdi risk · ücret. Pilot
//     P05-T030:116/608.
//  `nil` (taze fiyat yok) → tek OFFLINE satırı (`sk.terminal.grafik.canliYok`,
//  canlı dil; uydurma sayı ya da eski sayı kalmaz).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1) ═══════════════════
//  Her sayı sunucunun; burada yalnız birim çevirisi (P1X → $) ve biçim.
//

import SwiftUI

/// OFFLINE · canlı fiyat yok — taze fiyat gelmediğinde canlı satırların yerine.
struct SKTrainCanliYok: View {
    var body: some View {
        SKYuzeyDurumu(metin: "OFFLINE · no live price", dilAnahtari: "sk.terminal.grafik.canliYok")
    }
}

/// CANLI SONUÇ: brüt · ücret · net (P05 R). `acik == nil` → OFFLINE.
struct SKTrainCanliSonucSatirlari: View {
    let acik: SKTrainAcikSonuc?

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(AppLocale.t("sk.train.etiket.canliSonuc", value: "LIVE RESULT"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            if let a = acik {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.brut", value: "GROSS RESULT"),
                                 deger: SKTrainPara.pnl(a.brutP1x), degerRengi: SKTrainPara.renk(a.brutP1x))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.ucret", SKTrainPara.metin(a.ucretP1x)), deger: "")
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.net", value: "NET RESULT"),
                                 deger: SKTrainPara.pnl(a.netP1x), degerRengi: SKTrainPara.renk(a.netP1x))
                if let r = a.R {
                    SKKotasyonSatiri(etiket: "R", deger: SKSayi.sayi(r, hane: 2...2, dil: AppLocale.paraDili, isaretli: true),
                                     degerRengi: skParaYonRengi(r))
                }
            } else {
                SKTrainCanliYok()
            }
        }
    }
}

/// Kilitli plan: RİSK : ÖDÜL «1 : x» (brüt) · R:R · NET · BAŞA BAŞ HAREKETİ.
struct SKTrainPlanSatirlari: View {
    let rrBrut: Double
    let rrNet: Double?
    /// Başa baş: `d` $ · `p` % · `x` ATR katı (sunucunun `basaBas`ı; iki DTO aynı şekli taşır).
    let basaBas: (d: Double, p: Double, x: Double?)

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p01.rr", value: "RISK : REWARD"), deger: Self.rr(rrBrut))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p01.rrNet", value: "R:R · NET"), deger: rrNet.map(Self.rr) ?? "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.karne.basaBas", value: "Break-even move").buyukHarf(.dil),
                             deger: Self.basaBasMetni(basaBas), degerRengi: .rdlVeri)
        }
    }

    /// Pilot P01-T024:391 `'1 : '+x2(a/b)` — oran sunucunun, burada yalnız biçim.
    static func rr(_ x: Double) -> String {
        "1 : " + SKSayi.sayi(x, hane: 2, dil: AppLocale.paraDili)
    }

    /// Pilot P05-T030:651 `+$d · p% · x ATR` (ATR yoksa iki parça).
    static func basaBasMetni(_ b: (d: Double, p: Double, x: Double?)) -> String {
        let dil = AppLocale.paraDili
        let g = SKSayi.sayi(b.p, hane: 2, dil: dil)
        var parca = [SKSanalDolar.pnl(b.d, dil: dil), dil == .tr ? "%" + g : g + "%"]
        if let x = b.x { parca.append(SKSayi.carpan(x, dil: dil) + " ATR") }
        return parca.joined(separator: " · ")
    }
}

/// P05 GİRİŞ GECİKMESİ — şimdi girersen (sunucunun `p05Kaydi` ölçüsü). `nil` → OFFLINE.
struct SKTrainGirisGecikmesiSatirlari: View {
    let simdi: SKTrainTpSlGorunurDurumu.Canli.SimdiGirersen?

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(AppLocale.t("sk.train.p05.gecikme", value: "ENTRY DELAY"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                Spacer(minLength: 0)
                if let s = simdi {
                    Text(verbatim: SKM3Bicim.gecen(s.delayS))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(s.chase ? Color.rdlAmber : Color.rdlMetin)
                        .skTekSatir()
                }
            }
            if let s = simdi {
                let dil = AppLocale.paraDili
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p05.stopIsarette", value: "STOP AT FLAG"),
                                 deger: SKSayi.carpan(s.stopIsaretteAtr, dil: dil) + " ATR")
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p05.stopSimdi", value: "STOP NOW"),
                                 deger: SKSayi.carpan(s.stopATR, dil: dil) + " ATR",
                                 degerRengi: s.chase ? .rdlAmber : .rdlMetin)
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p05.riskSimdi", value: "AT RISK NOW"),
                                 deger: SKTrainPara.metin(s.riskP1x))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.ucret", SKTrainPara.metin(s.ucretP1x)), deger: "")
            } else {
                SKTrainCanliYok()
            }
        }
    }
}
