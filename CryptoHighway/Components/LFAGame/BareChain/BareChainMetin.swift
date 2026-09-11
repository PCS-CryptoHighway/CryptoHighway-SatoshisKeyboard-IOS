//
//  BareChainMetin.swift
//  CryptoHighway
//
//  ÇIPLAK ZİNCİR'İN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-12).
//
//  ⚠ NİYE AYRI TABLO: `Localizable.strings` bu depoda iki dilde de kardeş
//    hatların elinde ve orada kapışan iki hattan KAYBEDEN SESSİZ oluyor
//    (2026-09-10: 26 anahtar iz bırakmadan kayboldu). Her yüzey kendi
//    tablosunu taşır; bu hattınki `BareChain.strings`.
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ — yalnız `Localizable`a bakar.
//
//  ⚠ EN YEDEK BİR SÜS DEĞİL BİR KAPI: tablo bundle'a girmezse (hedef üyeliği
//    kaçarsa) `localizedString` ANAHTARIN KENDİSİNİ döndürür ve ekranda
//    "barechain.row.bare" yazar. Yedek o hâlde bile oyuncuya CÜMLE gösterir.
//
import Foundation

enum BareChainMetin {
    static let tablo = "BareChain"

    /// EN KANONİK GÖVDE — `en.lproj/BareChain.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "barechain.broken.carriedAtClose": "You were carrying when the chain closed.",
        "barechain.broken.carriedAtStart": "You were carrying when the run started.",
        "barechain.broken.notClosed": "The chain did not close. Nothing was read.",
        "barechain.note.lore": "Equipment shortens the middle of the loop. That is what it is for. BARE CHAIN removes the shortening — the same threshold, reached on your own count. What comes back is not a reward. It is a record of who did it.",
        "barechain.note.mantra": "NOTHING CARRIED IT.",
        "barechain.note.return": "No score, no combo, no drop, no rank. What comes back is a record.",
        "barechain.note.verify": "Read by the server from what it already sees: the three slots and the badge passive. Nothing to declare.",
        "barechain.record.broken": "The chain closed carried. It does not count as bare.",
        "barechain.record.kept": "Chain closed bare. The record is yours.",
        "barechain.record.unopened": "A vow needs something to give up.",
        "barechain.record.waiting": "Not yet closed bare.",
        "barechain.row.bare": "Nothing equipped. I close it myself.",
        "barechain.row.carrying": "Carrying. Unequip above and the chain closes bare.",
        "barechain.row.hint": "Opens the vow note.",
        "barechain.title": "BARE CHAIN",
    ]

    static func t(_ key: String) -> String {
        let yedek = enYedek[key] ?? key
        let cozulen = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: yedek, table: tablo)
        return cozulen.isEmpty ? yedek : cozulen
    }
}
