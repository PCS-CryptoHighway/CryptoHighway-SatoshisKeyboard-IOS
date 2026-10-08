//
//  FootingMetin.swift
//  CryptoHighway
//
//  THE FOOTING'İN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-11).
//
//  `Localizable.strings` kardeş hatların elinde; orada kapışan iki hattan
//  kaybeden SESSİZ oluyor (26 anahtar iz bırakmadan kaybolmuştu). Bu yüzey
//  KENDİ tablosunu taşır — `TallyMetin` · `ParallelLanesMetin` ile aynı kanon.
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ: bulamayınca HAM ANAHTARI ekrana basar.
//
import Foundation

enum FootingMetin {
    static let tablo = "Footing"

    /// EN KANONİK GÖVDE — `en.lproj/Footing.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "footing.a11y.locked": "Locked. %1$@. %2$d of %3$d.",
        "footing.a11y.missing": "Empty berth. This piece is gone. Earn it in LFA, button.",
        "footing.a11y.row": "Set footing, %1$@, %2$d pieces, %3$d missing",
        "footing.carry": "CARRY OVER",
        "footing.empty.body": "Stand the way you stand. Then write it down.",
        "footing.empty.title": "NOTHING WRITTEN YET.",
        "footing.locked.I": "FOOTING I opens at %d completed chains.",
        "footing.locked.II": "FOOTING II opens in the weekly top %d.",
        "footing.locked.progress": "%d / %d",
        "footing.mantra.earned": "THE MISSING PIECE IS EARNED.",
        "footing.mantra.neverStands": "THE GAME NEVER STANDS FOR YOU.",
        "footing.mantra.remembers": "A FOOTING REMEMBERS. IT DOES NOT LIFT.",
        "footing.mantra.wrote": "YOU WROTE THIS.",
        "footing.piece.missing": "EMPTY — this piece is gone.",
        "footing.piece.missing.cta": "EARN IT IN LFA",
        "footing.result.full": "Set. All %d pieces.",
        "footing.result.partial": "%1$d of %2$d set. %3$d berth(s) left empty.",
        "footing.set": "SET",
        "footing.set.confirm.body": "Setting this footing replaces %d piece(s) you never wrote down. They will not come back on their own.",
        "footing.set.confirm.cta": "REPLACE IT",
        "footing.set.confirm.title": "WHAT YOU HAVE ON IS NOT WRITTEN.",
        "footing.subtitle": "Six pieces, written down in your own hand.",
        "footing.title": "YOUR FOOTINGS",
        "footing.write": "WRITE THIS FOOTING",
        "footing.write.hint": "Name it. You will read this name later, not the game.",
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
