//
//  SKLfkBicim.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LFK metin ve biçim kapısı (I5-a)
//
//  Dizeler `SKLfk.strings`te (`laser.*` · `lfk.*`; EN kanonik gövde
//  `SKM4Metin.swift` › `SKLfkMetin.enYedek` ile BİREBİR). Eşya ve güç adı
//  sunucunun İngilizce adı değil, `baseId`nin tablo satırıdır. Nadirlik rengi
//  Merge Fall'ın rolleriyle AYNI (rol kuralı: aynı rol = aynı görünüm).
//

import SwiftUI

enum SKLfkBicim {
    static func f(_ anahtar: String, _ degerler: CVarArg...) -> String {
        String(format: SKLfkMetin.t(anahtar), locale: Locale(identifier: AppLocale.code), arguments: degerler)
    }

    static func esyaAdi(_ e: SKLfkEsyaDTO) -> String {
        let ad = SKLfkMetin.t("lfk.base.\(e.baseId).name")
        return e.plus > 0 ? "\(ad) +\(e.plus)" : ad
    }

    static func gucAdi(_ e: SKLfkEsyaDTO) -> String { SKLfkMetin.t("lfk.base.\(e.baseId).active") }

    static func gucAciklamasi(_ e: SKLfkEsyaDTO) -> String { SKLfkMetin.t("lfk.base.\(e.baseId).active.describe") }

    /// Pasif: `+6.3% targets burn longer` · `+92 ms combo window` (prototip `passiveText`).
    static func pasif(_ e: SKLfkEsyaDTO) -> String {
        guard let c = e.cekirdek else { return "—" }
        return deger(SKLfk.pasifDeger(c), c.taban.pasif.birim) + " " + SKLfkMetin.t("lfk.base.\(e.baseId).passive")
    }

    /// İkincil güç (prototip `affixText`).
    static func ikincil(_ e: SKLfkEsyaDTO) -> String {
        guard let c = e.cekirdek else { return "—" }
        return deger(SKLfk.ekDegeri(ek: c.ek, ekZar: c.ekZar, arti: c.arti), c.ek.aralik.birim) + " "
            + SKLfkMetin.t("lfk.affix.\(e.affix)")
    }

    private static func deger(_ v: Double, _ birim: SKLfkBirim) -> String {
        birim == .ms ? "+\(tam(Int(v))) ms" : "+" + yuzde(v) + "%"
    }

    private static func yuzde(_ v: Double) -> String {
        v == v.rounded() ? String(Int(v)) : String(format: "%.2f", v).replacingOccurrences(of: #"0+$"#, with: "", options: .regularExpression)
    }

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

    /// Gold: tamsa `12`, değilse `12.5`.
    static func gold(_ g: Double) -> String {
        g == g.rounded() ? String(Int(g)) : String(format: "%.1f", g)
    }

    static func nadirlikRengi(_ n: String) -> Color {
        switch n {
        case "rare": return .rdlVeri
        case "epic": return .rdlMenekse
        case "relic": return .rdlVurgu
        default: return .rdlSoluk
        }
    }

    static func nadirlikAdi(_ n: String) -> String {
        SKLfkMetin.t("lfk.rarity.\(["rare", "epic", "relic"].contains(n) ? n : "common")")
    }
}
