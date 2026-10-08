//
//  ZincirMetin.swift
//  CryptoHighway
//
//  ZİNCİR DURUŞUNUN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-15).
//  Kanon: `FootingMetin` · `TallyMetin` · `YukMetin`.
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ: bulamayınca HAM ANAHTARI ekrana basar.
//  ⚠ Aşağıdaki yedek, `en.lproj/Chain.strings`ten TÜRETİLDİ (elle kopya
//    değil). İkisi ayrışırsa çeviri bulunamadığında ekrana BAŞKA bir oyun
//    çıkar; nöbet eşitliği sınar.
//
import Foundation

enum ZincirMetin {
    static let tablo = "Chain"

    /// EN KANONİK GÖVDE — `en.lproj/Chain.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "chain.a11y.bare": "The chain is bare. %d berth(s) empty.",
        "chain.a11y.stands": "The chain stands at %1$@. Weakest link: %2$@.",
        "chain.bare.note": "An empty berth breaks the chain. It does not stand at all.",
        "chain.bare.title": "THE CHAIN IS BARE",
        "chain.here": "YOU STAND HERE",
        "chain.ladder": "CHAIN LADDER",
        "chain.locked": "NOT YET",
        "chain.stands": "THE CHAIN STANDS AT",
        "chain.truth": "A chain stands at its weakest link. Not its proudest one.",
        "chain.weakest": "Weakest link: %@",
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
