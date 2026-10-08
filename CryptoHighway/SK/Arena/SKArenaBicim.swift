//
//  SKArenaBicim.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · ARENA metin ve biçim kapısı (I5-d)
//
//  Dizeler `SKArena.strings` tablosundadır (`arena.*`; EN kanonik gövde
//  `SKM4Metin.swift` `SKArenaMetin.enYedek` ile BİREBİR). Biçimli dize bu
//  kapıdan geçer.
//

import Foundation

extension SKArenaMetin {
    static func f(_ anahtar: String, _ degerler: CVarArg...) -> String {
        String(format: t(anahtar), locale: Locale(identifier: AppLocale.code), arguments: degerler)
    }

    /// Lig adı kimlikten (`arena.league.<id>`), sunucunun İngilizce adı değil.
    static func lig(_ id: String) -> String { t("arena.league.\(id)") }

    /// "1st" · "2nd" · "3rd" · "4th" (prototip `fmtOrdinal`; TR "1." — tablo satırı).
    static func sira(_ n: Int) -> String {
        let son = n % 100
        let ek: String
        if (11...13).contains(son) { ek = "th" } else {
            switch n % 10 {
            case 1: ek = "st"
            case 2: ek = "nd"
            case 3: ek = "rd"
            default: ek = "th"
            }
        }
        return f("arena.ordinal", n, t("arena.ordinal.\(ek)"))
    }
}

enum SKArenaBicim {
    private static let tamBicim: NumberFormatter = {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.numberStyle = .decimal
        f.usesGroupingSeparator = true
        f.groupingSeparator = ","
        f.maximumFractionDigits = 0
        return f
    }()

    /// Puan / tam sayı: EN `12,345` · TR `12.345` (KARAR 52 i). Tek biçimleyici `SKSayi`.
    static func tam(_ n: Int, dil: SKParaDili) -> String { SKSayi.sayi(Double(n), hane: 0, dil: dil) }

    /// Gold (KARAR 52 i: 0–2 hane, gruplu): EN `12,500` · `12.5` · TR `12.500` · `12,5`.
    static func gold(_ g: Double, dil: SKParaDili) -> String { SKSayi.sayi(g, hane: 0...2, dil: dil) }

    /// Yüzde PnL: EN `+1.23%` · TR `-%0,40`; bilinmiyorsa "—" (uydurulmaz).
    static func yuzde(_ p: Double?, dil: SKParaDili) -> String {
        guard let p else { return "—" }
        return SKSayi.yuzde(p, dil: dil)
    }

    /// Dilsiz eski `1,234` (prototip `fmtInt`) — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func tam(_ n: Int) -> String { tamBicim.string(from: NSNumber(value: n)) ?? "\(n)" }

    /// ELO farkı: `+16` · `-16` · `0` (işaret `SKSanalDolar` gibi).
    static func fark(_ n: Int) -> String { n > 0 ? "+\(n)" : (n < 0 ? "-\(-n)" : "0") }

    /// Dilsiz eski gold: tamsa `10`, değilse `2.50` — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func gold(_ g: Double) -> String {
        g == g.rounded() ? String(Int(g)) : String(format: "%.2f", g)
    }

    /// Dilsiz eski yüzde PnL (`+1.23%`) — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func yuzde(_ p: Double?) -> String {
        guard let p else { return "—" }
        return SKSanalDolar.yuzde(p)
    }

    /// Halka saati: `2:59` (prototip `fmtClock`).
    static func saat(_ kalan: TimeInterval) -> String {
        let s = max(0, Int(kalan.rounded(.up)))
        return "\(s / 60):" + String(format: "%02d", s % 60)
    }
}
