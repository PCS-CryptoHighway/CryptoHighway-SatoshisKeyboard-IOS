//
//  SKStrikeBicim.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C4d → C5h)
//
//  STRIKE SAYI BİÇİMİ — prototip `core/format.ts`
//  =============================================
//
//  `fmtUsd` · `fmtSignedUsd` · `fmtPct` · `fmtLeverage` + taban puan. Sanal $
//  metni KARAR 52'den beri `SKSanalDolar` (dil zorunlu; tek biçimleyici).
//  Yüzde · kaldıraç · taban puan K6'dan beri (I-K6-1) `SKSayi`ye devreder:
//  dil zorunlu, ASCII eksi, TR `-%1,10` · `5,0x` · `%0,1`. Dilsiz eski
//  imzalar (U+2212, en-US) geçişte deprecated; I-K6-son siler.
//
//  ═══ YUVARLAMA KURALI (orkestra denetimi 7, 2026-09-26) ═══════════════════
//  Değer önce BASAMAĞA yuvarlanır, işaret ve renk YUVARLANMIŞ değerden okunur:
//  −0,004 → "$0.00" (işaretsiz, nötr) · −0,005 → "−$0.01" (kayıp) · 0,0049 →
//  "$0.00" · −0,0 → "$0.00". Yani "−$0.00" doğmaz ve "$0.00" yazan bir değer
//  kırmızı giymez. Tablo `tools/numbers/sk_strike_bicim_probe.swift`te koşar.
//
//  ⚠ ARAYÜZSÜZ: SwiftUI yok; nöbet bu dosyayı `swiftc` ile derler.
//

import Foundation

enum SKStrikeBicim {
    private static let eksi = "\u{2212}"

    /// Basamağa yuvarlanmış değer: "−$0.00" (negatif sıfır) doğmaz. Renk de
    /// bunu okur: metinde sıfır görünen değer kayıp kırmızısı giymez.
    static func yuvarla(_ n: Double, basamak: Int) -> Double {
        let k = pow(10.0, Double(basamak))
        let y = (n * k).rounded() / k
        return y == 0 ? 0 : y
    }

    /// Sanal $ (KARAR 52 · I1, 2026-10-03): tek biçimleyici `SKSanalDolar`a
    /// DEVREDER — dil zorunlu, ASCII eksi, TR `$10.000,00`. Prototip `fmtUsd`
    /// (U+2212 eksi, en-US sabit) KARAR 52 ile değişti. Yuvarlama kuralı aynı:
    /// cent'e yarım sıfırdan uzağa; "-$0.00" doğmaz (−0,004 → "$0.00").
    static func dolar(_ n: Double, dil: SKParaDili) -> String {
        SKSanalDolar.metin(n, dil: dil)
    }

    /// İşaretli sanal $ (KARAR 52): `+$0.75` · `-$0,75` · cent'e sıfır
    /// yuvarlanan `$0.00` İŞARETSİZ — PnL rolü `SKSanalDolar.pnl` (dil-rol
    /// dilimi, TF 2009 K3 kalıntısı; önce sıfırda `+` basıyordu). RENK yine
    /// `yuvarla(n, basamak: 2)` ile sıfırda nötr kalır.
    static func isaretliDolar(_ n: Double, dil: SKParaDili) -> String {
        SKSanalDolar.pnl(n, dil: dil)
    }

    /// `fmtPct(n, 2)`: EN `+1.10%` · `-1.10%` · `0.00%` · TR `-%1,10`. İşaret
    /// yuvarlanmış değerden (renk `yuvarla` ile aynı karar).
    static func yuzde(_ n: Double, dil: SKParaDili, basamak: Int = 2) -> String {
        SKSayi.yuzde(n, dil: dil, hane: basamak)
    }

    /// `fmtLeverage` (KARAR 62): EN `5.0x` · TR `5,0x`.
    static func kaldirac(_ x: Double, dil: SKParaDili) -> String { SKSayi.kaldirac(x, dil: dil) }

    /// Taban puan → EN `0.1%` · TR `%0,1`.
    static func bps(_ b: Int, dil: SKParaDili) -> String { SKSayi.bps(Double(b), dil: dil) }

    /// Dilsiz eski yüzde (`−1.10%`, U+2212) — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func yuzde(_ n: Double, basamak: Int = 2) -> String {
        let y = yuvarla(n, basamak: basamak)
        let s = String(format: "%.\(basamak)f%%", abs(y))
        return y > 0 ? "+" + s : (y < 0 ? eksi + s : s)
    }

    /// Dilsiz eski `fmtLeverage`: "5.0x".
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func kaldirac(_ x: Double) -> String { String(format: "%.1fx", x) }

    /// Dilsiz eski taban puan → "0.1%".
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func bps(_ b: Int) -> String {
        var s = String(format: "%.2f", Double(b) / 100)
        while s.hasSuffix("0") { s.removeLast() }
        if s.hasSuffix(".") { s.removeLast() }
        return s + "%"
    }
}
