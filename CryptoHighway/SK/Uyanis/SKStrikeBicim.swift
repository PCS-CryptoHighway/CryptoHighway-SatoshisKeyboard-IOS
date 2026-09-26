//
//  SKStrikeBicim.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C4d → C5h)
//
//  STRIKE SAYI BİÇİMİ — prototip `core/format.ts`, bütün sayılar en-US
//  ===================================================================
//
//  `fmtUsd` · `fmtSignedUsd` · `fmtPct` · `fmtLeverage` + taban puan. Mutlak
//  dolar metni `SKUyanisFiyat.metin` (tek yer; `dolar_isareti_guard`).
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

    /// Mutlak değer, `$` + binlik + iki ondalık — fiyat satırının biçimi
    /// (`SKUyanisFiyat`, tek yer; `dolar_isareti_guard`).
    static func usdMetin(_ n: Double) -> String { SKUyanisFiyat.metin(abs(n)) }

    /// Basamağa yuvarlanmış değer: "−$0.00" (negatif sıfır) doğmaz. Renk de
    /// bunu okur: metinde sıfır görünen değer kayıp kırmızısı giymez.
    static func yuvarla(_ n: Double, basamak: Int) -> Double {
        let k = pow(10.0, Double(basamak))
        let y = (n * k).rounded() / k
        return y == 0 ? 0 : y
    }

    /// `fmtUsd`: eksi işaretli, artı işaretsiz.
    static func dolar(_ n: Double) -> String {
        let y = yuvarla(n, basamak: 2)
        return y < 0 ? eksi + usdMetin(y) : usdMetin(y)
    }

    /// `fmtSignedUsd`.
    static func isaretliDolar(_ n: Double) -> String {
        let y = yuvarla(n, basamak: 2)
        return y > 0 ? "+" + usdMetin(y) : (y < 0 ? eksi + usdMetin(y) : usdMetin(y))
    }

    /// `fmtPct(n, 2)`.
    static func yuzde(_ n: Double, basamak: Int = 2) -> String {
        let y = yuvarla(n, basamak: basamak)
        let s = String(format: "%.\(basamak)f%%", abs(y))
        return y > 0 ? "+" + s : (y < 0 ? eksi + s : s)
    }

    /// `fmtLeverage`: "5.0x".
    static func kaldirac(_ x: Double) -> String { String(format: "%.1fx", x) }

    /// Taban puan → "0.1%".
    static func bps(_ b: Int) -> String {
        var s = String(format: "%.2f", Double(b) / 100)
        while s.hasSuffix("0") { s.removeLast() }
        if s.hasSuffix(".") { s.removeLast() }
        return s + "%"
    }
}
