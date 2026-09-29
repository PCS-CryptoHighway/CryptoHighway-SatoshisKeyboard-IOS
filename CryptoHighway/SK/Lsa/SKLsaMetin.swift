//
//  SKLsaMetin.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LSA metin kapısı (I5-b)
//
//  LSA'nın dizeleri `SKLfk.strings` tablosundadır (`lsa.*`; EN kanonik gövde
//  `SKM4Metin.swift` `SKLfkMetin.enYedek` ile BİREBİR). Biçimli dize bu
//  kapıdan geçer; eşya ve güç adı sunucunun İngilizce adı değil, `baseId`nin
//  tablo satırıdır (`lfk.base.<id>.name` · `.active`).
//

import Foundation

enum SKLsaMetin {
    static func t(_ anahtar: String) -> String { SKLfkMetin.t(anahtar) }

    static func f(_ anahtar: String, _ degerler: CVarArg...) -> String {
        String(format: SKLfkMetin.t(anahtar), locale: Locale(identifier: AppLocale.code), arguments: degerler)
    }

    static func esyaAdi(_ e: SKLsaEsyaDTO) -> String { SKLfkMetin.t("lfk.base.\(e.baseId).name") }

    static func gucAdi(_ e: SKLsaEsyaDTO) -> String { SKLfkMetin.t("lfk.base.\(e.baseId).active") }

    private static let tamBicim: NumberFormatter = {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.numberStyle = .decimal
        f.usesGroupingSeparator = true
        f.groupingSeparator = ","
        f.maximumFractionDigits = 0
        return f
    }()

    /// Puan: `12,345` (prototip `fmtInt`).
    static func tam(_ n: Int) -> String { tamBicim.string(from: NSNumber(value: n)) ?? "\(n)" }

    /// Gold: tamsa `12`, değilse `12.5` (sunucu gold'u kuruşlu olabilir).
    static func gold(_ g: Double) -> String {
        g == g.rounded() ? String(Int(g)) : String(format: "%.2f", g)
    }

    /// Halka saati: `2:59` (prototip `fmtClock`).
    static func saat(_ kalan: TimeInterval) -> String {
        let s = max(0, Int(kalan.rounded(.up)))
        return "\(s / 60):" + String(format: "%02d", s % 60)
    }
}
