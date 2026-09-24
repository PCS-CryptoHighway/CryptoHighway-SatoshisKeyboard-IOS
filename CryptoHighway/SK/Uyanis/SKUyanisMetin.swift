//
//  SKUyanisMetin.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C)
//
//  UYANIŞIN METİN KAPISI — kendi tablosu (`SKUyanis.strings`), kendi yedeği.
//  Kanon: `YukMetin` · `FootingMetin` · `TallyMetin`.
//
//  ⚠ AYRI TABLO, BİLEREK (not §9): kabuk dili oturumu `Localizable.strings`e
//    yazıyor; uyanışın satırları orada doğsaydı iki oturum aynı dosyada
//    çakışırdı. TR taslaktır, Reader onayına.
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ: bulamayınca HAM ANAHTARI ekrana basar.
//
import Foundation

enum SKUyanisMetin {
    static let tablo = "SKUyanis"

    /// EN KANONİK GÖVDE — `en.lproj/SKUyanis.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "uyanis.ai": "I've been asleep since 2009. The market is live. Want to feel it?",
        "uyanis.fiyat.parite": "BTC / USDT",
        "uyanis.istem": "Tap the keyboard",
        "uyanis.rozet.canli": "LIVE",
        "uyanis.rozet.cevrimdisi": "OFFLINE",
        "uyanis.satir1": "> 2009. Satoshi wrote Bitcoin on this keyboard.",
        "uyanis.satir2": "> Then it went dark.",
        "uyanis.serit.baglaniyor": "Connecting",
        "uyanis.serit.canli": "Live data",
        "uyanis.serit.cevrimdisi": "Offline",
        "uyanis.serit.sanal": "Virtual $",
    ]

    static func t(_ key: String) -> String {
        let yedek = enYedek[key] ?? key
        let cozulen = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: yedek, table: tablo)
        return cozulen.isEmpty ? yedek : cozulen
    }
}
