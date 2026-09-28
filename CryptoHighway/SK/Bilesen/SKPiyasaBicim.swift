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

    /// `fmtPrice`: fiyat küçüldükçe basamak artar (token fiyatı 0.00003 olabilir).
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

    /// Token fiyatı sanal $ — basamak fiyata göre (`SKUyanisFiyat` iki basamakta kalır; 0.00003 sığmaz).
    static func dolarFiyat(_ p: Double) -> String { "$" + fiyat(p) }

    /// Ticker öneki (prototip `$AMOWL`): para değil, ad.
    static func ticker(_ t: String) -> String { "$" + t }

    /// Token adedi: 1 234.5 → "1,234.5"; küçükse iki basamak.
    static func adet(_ n: Double) -> String {
        let m = abs(n)
        return (n < 0 ? eksi : "") + (m >= 100 ? sayi(m, basamak: 1) : sayi(m, basamak: 2))
    }

    /// Yüzde, oran girdisiyle (0.052 → "+5.2%"); işaret yuvarlanmış değerden.
    static func oranYuzde(_ oran: Double, basamak: Int = 1) -> String {
        SKStrikeBicim.yuzde(oran * 100, basamak: basamak)
    }

    /// Baz puan → "1%" · "1.5%".
    static func bps(_ bps: Double) -> String {
        let y = bps / 100
        return y == y.rounded() ? String(format: "%.0f%%", y) : String(format: "%.1f%%", y)
    }

    /// `fmtAgo`: "4m" · "1h 08m" · "3d".
    static func once(_ sn: TimeInterval) -> String {
        let s = max(0, Int(sn))
        if s < 60 { return "\(s)s" }
        let dk = s / 60
        if dk < 60 { return "\(dk)m" }
        let sa = dk / 60
        if sa < 24 { return "\(sa)h " + String(format: "%02dm", dk % 60) }
        return "\(sa / 24)d"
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
