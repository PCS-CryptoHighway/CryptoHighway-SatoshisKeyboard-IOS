//
//  SKKarne.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · karne: brüt → ücret → net (TI-2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  İki katman, tek kart (`SKYuzeyKarti`, `sk.train.etiket.karne`):
//   1. TUR SONUCU — son kapanan turun sırası: GROSS RESULT (kalıbın `sonuc.
//      brutP1x`i varsa) → FEE (`ucretP1x`) → [funding net, yalnız P08 perp]
//      → NET RESULT (`netP1x`). Terminalin kapanış karnesiyle aynı dil
//      (KARAR 10 analiz dili: önce sayı, cümle ⓘ'de).
//   2. SEFER — bakiye ya da NET (KARAR 39: `baslangicP1x == 0` → bakiye
//      satırı YOK, `bakiyeP1x` = Σ tur net = NET RESULT) · karne puanı
//      (`karne.puan`, yalnız sunucu verdiyse) · ödül (yalnız `odul` geldiyse).
//
//  ═══ KURAL (§3.11 · KARAR 61 · `sk_train_guard` T1) ══════════════════════
//  İstemci HESAP YAPMAZ: her sayı DTO'dan okunur. Brüt satırı sunucu
//  `brutP1x` göndermediyse ÇİZİLMEZ — net + ücretten geri türetilmez.
//  Funding satırı ücret DEĞİLDİR (KARAR 41): ayrı satır, ayrı söz.
//  P1X → ekranda VIRTUAL $ (h.34): birim çevrimi kesin `Decimal`de
//  (`SKCoinPara.p1xDolar`, `dolarMetni` ile aynı yol), metin ve renk tek
//  geçitlerden (`SKSanalDolar.metin/pnl` · `skParaYonRengi`, KARAR 52 ·
//  `sk_pnl_renk_guard`) — burada para matematiği yok, yalnız gösterim.
//
//  ═══ ÖDÜL (KARAR 35) ══════════════════════════════════════════════════════
//  Bugün KARAR 4 tablosunun 9 Train satırı `null` → `odul` alanı hiç gelmez →
//  satır yok. Gelirse yalnız `gold` çizilir (nötr renk: altın çapası
//  `altin_yasasi` izin listesinden geçmeden açılmaz — ödül ilk geldiğinde
//  TI-K sınıflar); `rozetId` ham kimliktir, oyuncu
//  sözü değil (rozetin adı TI-4'ün yol merdiveninde).
//

import SwiftUI

// MARK: - Para (gösterim)

/// P1X tamsayısının ekran metni — hesap değil, birim (100 P1X = $1).
enum SKTrainPara {
    /// Birim çevrimi (gösterim): tamsayı P1X → sanal $, kesin `Decimal` bölümü.
    static func dolar(_ p1x: Int) -> Double {
        NSDecimalNumber(decimal: Decimal(p1x) / SKCoinPara.p1xDolar).doubleValue
    }

    /// `$1,234.56` · `-$0.75` (TR `$1.234,56`).
    static func metin(_ p1x: Int) -> String {
        SKSanalDolar.metin(dolar(p1x), dil: AppLocale.paraDili)
    }

    /// PnL: `+$0.75` · `-$0.75` · sıfır İŞARETSİZ `$0.00` (`SKSanalDolar.pnl`).
    static func pnl(_ p1x: Int) -> String {
        SKSanalDolar.pnl(dolar(p1x), dil: AppLocale.paraDili)
    }

    /// Yön rengi — metnin yönünden (`skParaYonRengi`; sıfır nötr).
    static func renk(_ p1x: Int) -> Color {
        skParaYonRengi(dolar(p1x))
    }
}

// MARK: - Sonuç ağacı okuyucusu

extension Dictionary where Key == String, Value == SKHamJSON {
    /// Sunucunun tamsayı P1X alanı (`brutP1x` · `funding.netP1x`); yoksa `nil`.
    func p1x(_ anahtar: String) -> Int? {
        guard let n = self[anahtar]?.sayi, n.isFinite, n == n.rounded() else { return nil }
        return Int(exactly: n)
    }
}

extension SKHamJSON {
    var nesneDegeri: [String: SKHamJSON]? {
        if case .nesne(let o) = self { return o }
        return nil
    }

    var metinDegeri: String? {
        if case .metin(let s) = self { return s }
        return nil
    }
}

// MARK: - Karne

struct SKKarne: View {
    let sefer: SKTrainSeferDTO
    /// Son KAPANAN tur (net'i olan); yoksa tur bölümü çizilmez.
    let tur: SKTrainTurDTO?

    var body: some View {
        SKYuzeyKarti(baslik: "SCORECARD", dilAnahtari: "sk.train.etiket.karne", bilgi: "train.lesson",
                     rozet: SKRozet(metin: AppLocale.t("sk.rozet.sanal", value: "VIRTUAL $"), renk: .rdlSoluk, bicim: .ciplak)) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                if let tur, let net = tur.netP1x {
                    // P04: kapanan turun bölgeleri (sunucunun `sonuc.bolgeler`i) brüt/ücret/net'in üstünde.
                    if tur.kalip == .bolge {
                        SKBolgeKarnesi(tur: tur)
                    }
                    SKTurSonucu(tur: tur, net: net)
                    Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                }
                seferBolumu
            }
        }
    }

    @ViewBuilder
    private var seferBolumu: some View {
        SKKarneSatiri(etiket: seferEtiketi, deger: seferDegeri.0, renk: seferDegeri.1, buyuk: true)
        if let puan = sefer.karne?["puan"]?.sayi, puan.isFinite {
            SKKarneSatiri(etiket: AppLocale.t("sk.train.etiket.karne", value: "SCORECARD"),
                          deger: SKSayi.sayi(puan, hane: 0, dil: AppLocale.paraDili), renk: .rdlMetin)
        }
        if let gold = sefer.odul?.gold {
            HStack {
                Spacer(minLength: 0)
                SKParaCipi(deger: "+\(gold)", birim: .gold)
            }
        }
    }

    /// KARAR 39: başlangıç 0 → seferin sayısı NET RESULT'tır, bakiye yok.
    private var seferEtiketi: String {
        let sefer = AppLocale.t("sk.train.etiket.sefer", value: "CAMPAIGN")
        guard self.sefer.baslangicP1x == 0 else { return sefer }
        return sefer + " · " + AppLocale.t("sk.train.etiket.net", value: "NET RESULT")
    }

    private var seferDegeri: (String, Color) {
        if sefer.baslangicP1x == 0 {
            return (SKTrainPara.pnl(sefer.bakiyeP1x), SKTrainPara.renk(sefer.bakiyeP1x))
        }
        return (SKTrainPara.metin(sefer.bakiyeP1x), .rdlMetin)
    }
}

/// Bir turun brüt → ücret → (funding) → net sırası.
struct SKTurSonucu: View {
    let tur: SKTrainTurDTO
    let net: Int

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            if let brut = tur.sonuc?.p1x("brutP1x") {
                SKKarneSatiri(etiket: AppLocale.t("sk.train.etiket.brut", value: "GROSS RESULT"),
                              deger: SKTrainPara.pnl(brut), renk: SKTrainPara.renk(brut))
            }
            SKKarneSatiri(etiket: String(format: AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@"), SKTrainPara.metin(tur.ucretP1x)),
                          deger: nil, renk: .rdlSoluk)
            if let funding = tur.sonuc?["funding"]?.nesneDegeri, let fNet = funding.p1x("netP1x") {
                SKKarneSatiri(etiket: SKFundingSatiri.etiket, deger: SKTrainPara.pnl(fNet), renk: SKTrainPara.renk(fNet))
            }
            SKKarneSatiri(etiket: AppLocale.t("sk.train.etiket.net", value: "NET RESULT"),
                          deger: SKTrainPara.pnl(net), renk: SKTrainPara.renk(net), buyuk: true)
        }
    }
}

/// Etiket solda, değer sağda; tek satır sözleşmesi.
struct SKKarneSatiri: View {
    let etiket: String
    let deger: String?
    var renk: Color = .rdlMetin
    /// NET satırı büyük değer rolünde (`.buyukDeger`).
    var buyuk = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Text(verbatim: etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Spacer(minLength: 0)
            if let deger {
                Text(verbatim: deger)
                    .rdlYazi(buyuk ? .buyukDeger : .satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(renk)
                    .skTekSatir()
            }
        }
    }
}
