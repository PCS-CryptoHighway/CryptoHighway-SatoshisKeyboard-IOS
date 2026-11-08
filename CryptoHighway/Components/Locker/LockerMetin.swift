//
//  LockerMetin.swift
//  CryptoHighway
//
//  THE PROOF LOCKER'IN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-12).
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ — yalnız `Localizable`a bakar ve
//    bulamayınca ham anahtarı ekrana basar.
//
import Foundation

enum LockerMetin {
    static let tablo = "Locker"

    /// EN KANONİK GÖVDE — `en.lproj/Locker.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "locker.a11y.hint": "Opens the screen that earns it",
        "locker.a11y.tile": "%1$@, %2$@, key: %3$@",
        "locker.counter": "%1$d / %2$d PROVEN",
        "locker.empty.body": "Every tile below is drawn in full and carries its own key. Read what opens it before you spend a single day.",
        "locker.empty.title": "NOTHING EARNED. NOTHING HIDDEN.",
        "locker.goto.interchange": "OPEN THE PASS",
        "locker.goto.seal": "OPEN THE ORDER",
        "locker.goto.watch": "OPEN THE WATCH",
        "locker.key.interchange": "%1$@ · Interchange %2$d · %3$d HXP",
        "locker.key.seal": "Your Order takes the week, and you were in it.",
        "locker.key.seal.held": "%d sealed",
        "locker.key.seal.noOrder": "Join an Order. Contribute. Let the week be theirs.",
        "locker.key.watch": "Day %d+ unbroken",
        "locker.lore": "A locker is not a reward. It is the record of the days you did not break. Every door in here is glass: you can read what opens it long before you can open it. The key is never money and never luck — it is the same day, kept again.",
        "locker.mantra": "What you held, you wear. — The Reader",
        "locker.rail.interchange.rule": "The free lane is paid in days, never in money.",
        "locker.rail.seal.rule": "An Order takes the week, not a player. No contribution, no seal.",
        "locker.rail.watch.rule": "The day is kept or it is not. Nothing in here restores a broken chain.",
        "locker.rule.noSale": "Nothing in this locker is for sale.",
        "locker.state.earned": "EARNED",
        "locker.state.locked": "LOCKED",
        "locker.state.owned": "OWNED",
        "locker.state.waiting": "WAITING FOR YOU",
        "locker.subtitle": "Every door in here is glass.",
        "locker.title": "THE PROOF LOCKER",
        "locker.row": "The Proof Locker",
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
