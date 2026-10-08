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

    /// Pasif: EN `+6.3% targets burn longer` · TR `+%6,3 …` · `+92 ms …`
    /// (prototip `passiveText`; sayı `SKSayi`, K6 · I-K6-1).
    static func pasif(_ e: SKLfkEsyaDTO, dil: SKParaDili) -> String {
        guard let c = e.cekirdek else { return "—" }
        return deger(SKLfk.pasifDeger(c), c.taban.pasif.birim, dil) + " " + SKLfkMetin.t("lfk.base.\(e.baseId).passive")
    }

    /// İkincil güç (prototip `affixText`), dilli sayı.
    static func ikincil(_ e: SKLfkEsyaDTO, dil: SKParaDili) -> String {
        guard let c = e.cekirdek else { return "—" }
        return deger(SKLfk.ekDegeri(ek: c.ek, ekZar: c.ekZar, arti: c.arti), c.ek.aralik.birim, dil) + " "
            + SKLfkMetin.t("lfk.affix.\(e.affix)")
    }

    /// `+92 ms` · EN `+6.3%` · TR `+%6,3` (0–2 hane, sondaki sıfır düşer).
    private static func deger(_ v: Double, _ birim: SKLfkBirim, _ dil: SKParaDili) -> String {
        birim == .ms ? "+\(tam(Int(v), dil: dil)) ms" : SKSayi.yuzde(v, dil: dil, hane: 0...2)
    }

    /// Puan / tam sayı: EN `12,345` · TR `12.345` (KARAR 52 i). Tek biçimleyici `SKSayi`.
    static func tam(_ n: Int, dil: SKParaDili) -> String { SKSayi.sayi(Double(n), hane: 0, dil: dil) }

    /// Gold (KARAR 52 i: 0–2 hane, gruplu): EN `12,500` · `12.5` · TR `12.500` · `12,5`.
    static func gold(_ g: Double, dil: SKParaDili) -> String { SKSayi.sayi(g, hane: 0...2, dil: dil) }

    /// Dilsiz eski pasif (`+6.3%`, en-US) — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func pasif(_ e: SKLfkEsyaDTO) -> String {
        guard let c = e.cekirdek else { return "—" }
        return deger(SKLfk.pasifDeger(c), c.taban.pasif.birim) + " " + SKLfkMetin.t("lfk.base.\(e.baseId).passive")
    }

    /// Dilsiz eski ikincil güç — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func ikincil(_ e: SKLfkEsyaDTO) -> String {
        guard let c = e.cekirdek else { return "—" }
        return deger(SKLfk.ekDegeri(ek: c.ek, ekZar: c.ekZar, arti: c.arti), c.ek.aralik.birim) + " "
            + SKLfkMetin.t("lfk.affix.\(e.affix)")
    }

    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")
    private static func deger(_ v: Double, _ birim: SKLfkBirim) -> String {
        birim == .ms ? "+\(tam(Int(v))) ms" : "+" + yuzde(v) + "%"
    }

    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")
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

    /// Dilsiz eski puan `12,345` (prototip `fmtInt`) — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func tam(_ n: Int) -> String { tamBicim.string(from: NSNumber(value: n)) ?? "\(n)" }

    /// Dilsiz eski gold: tamsa `12`, değilse `12.5` — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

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
