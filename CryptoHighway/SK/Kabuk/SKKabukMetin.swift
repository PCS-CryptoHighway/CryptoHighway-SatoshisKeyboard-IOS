//
//  SKKabukMetin.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu · `SKKabuk.strings` METİN KAPISI (I4-K2)
//
//  Kabuk 2'nin yeni metinleri kendi tablosunda (`Localization/{en,tr}.lproj/
//  SKKabuk.strings`). Neden `Localizable` değil: aynalı `sk.*` anahtarlarının
//  evi Server'dır ve iOS'ta elle değişmez (`ayna.py --i18n`, I-A1); kabuğun
//  YERLİ metni (kapı rozeti, sekme rozeti, sayfa açıklaması) aynaya girmez.
//  Emsal `SKM4Metin`: kendi tablo, kendi EN yedeği.
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ — yalnız `Localizable`a bakar. Kabuk 2
//    metni yalnız `SKKabukMetin.t` ile okunur.
//

import Foundation

enum SKKabukMetin {
    static let tablo = "SKKabuk"

    /// EN KANONİK GÖVDE — `en.lproj/SKKabuk.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "kabuk.kapi.kapali": "CLOSED",
        "kabuk.kapi.ipucu": "Closed right now",
        "kabuk.kapali.yon": "%@ ›",
        "kabuk.rozet.toplanacak": "%d to collect",
        "kabuk.rozet.seri": "Streak at risk",
        "kabuk.sayfa.akis": "Real players' big opens and liquidations. No bots, no names.",
        "kabuk.sayfa.jeton": "Checks on the selected coin, filled only from a live source.",
        "kabuk.sayfa.tahta": "Today's Fun board: real players, reset at 00:00 UTC.",
    ]

    static func t(_ key: String) -> String { SKM4Metin.coz(key, tablo: tablo, yedek: enYedek) }

    static func t(_ key: String, _ args: CVarArg...) -> String {
        TurkceSayiEki.bicimle(t(key), args, dil: AppLocale.code)
    }
}
