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
//  ⚠ Sözü: katalogda `sk.train.*` funding anahtarı YOK (Server i18n'de yok;
//    ayna elle yazılmaz). "FUNDING" iki dilde aynı kalan borsa terimidir
//    (KARAR 57: İngilizce kalan terim EN ile birebir) → TEK yerde
//    (`SKFundingSatiri.etiket`) sabit; Server anahtarı doğunca TI-K bu tek
//    satırı `AppLocale.t`ye bağlar.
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
        return SKSanalDolar.fiyat(p)
    }

    /// Adet dizesi float'a uğramaz; yalnız ayraç dile göre (KARAR 52 i).
    private var adet: String {
        guard let d = SKCoinPara.ondalik(dolum.adet) else { return dolum.adet }
        return SKCoinPara.adetMetni(d, dil: AppLocale.paraDili)
    }
}

/// P08 funding satırı — ücret değil, dolum değil (KARAR 41).
struct SKFundingSatiri: View {
    /// Borsa terimi, iki dilde aynı (dosya başı ⚠).
    static let etiket = "FUNDING"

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
                Text(verbatim: SKSanalDolar.yuzde(oran * 100))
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
