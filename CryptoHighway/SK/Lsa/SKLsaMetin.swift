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

    /// Çoğul metin (`SKLfk.stringsdict`, iOS Blok 156).
    static func cogul(_ anahtar: String, _ degerler: CVarArg...) -> String { AppLocale.cogul(tablo: SKLfkMetin.tablo, anahtar, degerler) }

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

    /// Puan / tam sayı: EN `12,345` · TR `12.345` (KARAR 52 i). Tek biçimleyici `SKSayi`.
    static func tam(_ n: Int, dil: SKParaDili) -> String { SKSayi.sayi(Double(n), hane: 0, dil: dil) }

    /// Gold (KARAR 52 i: 0–2 hane, gruplu): EN `12,500` · `12.5` · TR `12.500` · `12,5`.
    static func gold(_ g: Double, dil: SKParaDili) -> String { SKSayi.sayi(g, hane: 0...2, dil: dil) }

    /// Dilsiz eski puan `12,345` (prototip `fmtInt`) — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func tam(_ n: Int) -> String { tamBicim.string(from: NSNumber(value: n)) ?? "\(n)" }

    /// Dilsiz eski gold: tamsa `12`, değilse `12.50` — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func gold(_ g: Double) -> String {
        g == g.rounded() ? String(Int(g)) : String(format: "%.2f", g)
    }

    /// Halka saati: `2:59` (prototip `fmtClock`).
    static func saat(_ kalan: TimeInterval) -> String {
        let s = max(0, Int(kalan.rounded(.up)))
        return "\(s / 60):" + String(format: "%02d", s % 60)
    }
}
