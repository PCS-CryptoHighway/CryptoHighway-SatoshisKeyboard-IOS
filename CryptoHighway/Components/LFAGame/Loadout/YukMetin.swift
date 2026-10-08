//
//  YukMetin.swift
//  CryptoHighway
//
//  TAŞINAN YÜK'ÜN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-15).
//  Kanon: `FootingMetin` · `TallyMetin` · `ParallelLanesMetin`.
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ: bulamayınca HAM ANAHTARI ekrana basar.
//
import Foundation

enum YukMetin {
    static let tablo = "Loadout"

    /// EN KANONİK GÖVDE — `en.lproj/Loadout.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "loadout.a11y.bare": "%@, bare.",
        "loadout.a11y.carried": "%1$@, carrying %2$@.",
        "loadout.bare": "BARE",
        "loadout.dial.fire": "FIRE STACK",
        "loadout.dial.omegatsu": "OMEGATSU",
        "loadout.dial.tap": "TAP CEILING",
        "loadout.note": "Three dials your run starts with. Strip the slots and they fall back here.",
        "loadout.title": "WHAT PLAY LOADS",
    ]

    static func t(_ key: String) -> String {
        let yedek = enYedek[key] ?? key
        let cozulen = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: yedek, table: tablo)
        return cozulen.isEmpty ? yedek : cozulen
    }

    static func tf(_ key: String, _ args: CVarArg...) -> String {
        TurkceSayiEki.bicimle(t(key), args, dil: AppLocale.code)
    }
}
