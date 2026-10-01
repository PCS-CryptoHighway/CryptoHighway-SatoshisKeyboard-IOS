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

    /// `1,234` (prototip `fmtInt`).
    static func tam(_ n: Int) -> String { tamBicim.string(from: NSNumber(value: n)) ?? "\(n)" }

    /// ELO farkı: `+16` · `-16` · `0` (işaret `SKSanalDolar` gibi).
    static func fark(_ n: Int) -> String { n > 0 ? "+\(n)" : (n < 0 ? "-\(-n)" : "0") }

    /// Gold: tamsa `10`, değilse `2.50`.
    static func gold(_ g: Double) -> String {
        g == g.rounded() ? String(Int(g)) : String(format: "%.2f", g)
    }

    /// Yüzde PnL: `+1.23%` · `−0.40%`; bilinmiyorsa "—" (uydurulmaz).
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
