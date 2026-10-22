//
//  SKPiyasaBicim.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · piyasa ekranlarının sayı biçimi (I4-B)
//
//  Prototip `core/format.ts`in kalan yarısı: `fmtPrice` (küçük fiyatlar için
//  anlamlı basamak), `fmtAgo`, token adedi. `fmtCompact` (57.6K) TAŞINMADI:
//  para yüzeyinde rakam daima tamdır (`para_yuzeyi_tam_rakam_guard` Y1).
//  Dolar ve yüzde `SKStrikeBicim`den (tek yer); burada YENİ dolar biçimi
//  doğmaz. Yalnız biçim — para matematiği yok.
//
//  K6 (I-K6-1): dilli imzalar tek biçimleyici `SKSayi`ye devreder — hane
//  tablosu `fiyatBasamagi` (4/6 bantları kalkar: `0.2326` → `0.23257`),
//  eksi ASCII ve `$`dan önce (`-$5,000`). Dilsiz eski imzalar (U+2212,
//  4/6 bandı) geçişte deprecated; I-K6-son siler.
//

import Foundation

enum SKPiyasaBicim {
    private static let eksi = "\u{2212}"

    private static func sayi(_ n: Double, basamak: Int) -> String {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.numberStyle = .decimal
        f.usesGroupingSeparator = true
        f.groupingSeparator = ","
        f.minimumFractionDigits = basamak
        f.maximumFractionDigits = basamak
        return f.string(from: NSNumber(value: n)) ?? "—"
    }

    /// `fmtPrice`: EN `0.23257` · `81,108.11` · TR `0,23257` · `81.108,11` —
    /// hane `fiyatBasamagi` (KARAR 52 i, tek tablo). `$` yok.
    static func fiyat(_ p: Double, dil: SKParaDili) -> String { SKSayi.fiyatSayisi(p, dil: dil) }

    /// Token fiyatı sanal $: EN `$0.00003000` · TR `$0,00003000` · `-$5,000`.
    static func dolarFiyat(_ p: Double, dil: SKParaDili) -> String { SKSayi.fiyat(p, dil: dil) }

    /// Token adedi: EN `1,234.5` · TR `1.234,5`; 100 altı iki hane.
    static func adet(_ n: Double, dil: SKParaDili) -> String {
        SKSayi.sayi(n, hane: abs(n) >= 100 ? 1 : 2, dil: dil)
    }

    /// Yüzde, oran girdisiyle: 0.052 → EN `+5.2%` · TR `+%5,2`.
    static func oranYuzde(_ oran: Double, dil: SKParaDili, basamak: Int = 1) -> String {
        SKSayi.yuzde(oran * 100, dil: dil, hane: basamak)
    }

    /// Baz puan → EN `1%` · `1.5%` · TR `%1` · `%1,5`.
    static func bps(_ bps: Double, dil: SKParaDili) -> String { SKSayi.bps(bps, dil: dil, hane: 0...1) }

    /// Dilsiz eski `fmtPrice` (4/6 bandı, U+2212) — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func fiyat(_ p: Double) -> String {
        let m = abs(p)
        let basamak: Int
        if m >= 1000 { basamak = 2 }
        else if m >= 1 { basamak = 3 }
        else if m >= 0.01 { basamak = 4 }
        else if m >= 0.0001 { basamak = 6 }
        else { basamak = 8 }
        return (p < 0 ? eksi : "") + sayi(m, basamak: basamak)
    }

    /// Dilsiz eski token fiyatı (`$−` sırası) — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func dolarFiyat(_ p: Double) -> String { "$" + fiyat(p) }

    /// Ticker öneki (prototip `$AMOWL`): para değil, ad.
    static func ticker(_ t: String) -> String { "$" + t }

    /// Dilsiz eski token adedi: "1,234.5" — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func adet(_ n: Double) -> String {
        let m = abs(n)
        return (n < 0 ? eksi : "") + (m >= 100 ? sayi(m, basamak: 1) : sayi(m, basamak: 2))
    }

    /// Dilsiz eski oran yüzdesi ("+5.2%") — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func oranYuzde(_ oran: Double, basamak: Int = 1) -> String {
        SKStrikeBicim.yuzde(oran * 100, basamak: basamak)
    }

    /// Dilsiz eski baz puan ("1.5%") — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func bps(_ bps: Double) -> String {
        let y = bps / 100
        return y == y.rounded() ? String(format: "%.0f%%", y) : String(format: "%.1f%%", y)
    }

    /// `fmtAgo`: "4m" · "1h 08m" · "31h 05m" — TR "4 dk" · "1 sa 08 dk" · "31 sa 05 dk"
    /// (dil-rol: tek kapı `SKGecenSure`, KARAR 58 d).
    static func once(_ sn: TimeInterval) -> String {
        SKGecenSure.kisa(sn, dil: AppLocale.paraDili)
    }

    /// UTC "HH:mm".
    static func saat(_ t: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = "HH:mm"
        return f.string(from: t)
    }

    // Sunucu `toISOString()` (kesirli saniye) — ikisi de denenir.
    private static let isoKesirli: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    private static let isoDuz: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    static func tarih(_ iso: String?) -> Date? {
        guard let iso else { return nil }
        return isoKesirli.date(from: iso) ?? isoDuz.date(from: iso)
    }
}
