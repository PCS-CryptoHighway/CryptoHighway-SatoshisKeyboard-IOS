//
//  KeyNetworkMetin.swift
//  CryptoHighway
//
//  THE WAY IN'İN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-12).
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ — yalnız `Localizable`a bakar ve
//    bulamayınca ham anahtarı ekrana basar.
//
import Foundation

enum KeyNetworkMetin {
    static let tablo = "KeyNetwork"

    /// Çoğul metin (`KeyNetwork.stringsdict`, iOS Blok 156): EN one/other, TR tek biçim.
    static func cogul(_ key: String, _ args: CVarArg...) -> String { AppLocale.cogul(tablo: tablo, key, args) }

    /// EN KANONİK GÖVDE — `en.lproj/KeyNetwork.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "wayin.a11y.hint": "Opens the screen where this key is earned.",
        "wayin.a11y.locked": "%1$@. Locked. Key: %2$@. Progress %3$@.",
        "wayin.a11y.open": "%1$@. Open. Key held: %2$@.",
        "wayin.count": "%1$d/%2$d",
        "wayin.gate.slot.how": "Items fall in LFA. The Caravan lists them for Gold.",
        "wayin.gate.slot.opens": "The set badge and its passive.",
        "wayin.gate.slot.title": "THE THIRD SLOT",
        "wayin.gate.terminal.how": "The Caravan lists one for %d Gold. One chain a day pays it.",
        "wayin.gate.terminal.key": "A Keyboard equipped in the Crypto slot.",
        "wayin.gate.terminal.opens": "Positions in the Terminal.",
        "wayin.gate.terminal.title": "THE TERMINAL DOOR",
        "wayin.key.label": "KEY",
        "wayin.lede": "Every door here names its key and counts your steps.",
        "wayin.lore": "A door you cannot read is not difficulty; it is noise. Difficulty is a door whose key is written on it in plain letters and still takes you days. Read the key. Count the steps. Then decide whether you want what is behind it — that decision is the training.",
        "wayin.mantra": "Every door says what opens it. — The Reader",
        "wayin.opens.label": "OPENS",
        "wayin.origin.delivered": "DELIVERED WITH A PLAN",
        "wayin.origin.earned": "EARNED",
        "wayin.rule.copy": "Earned or delivered, a key opens the same door. Only the earned one is gold.",
        "wayin.rule.read": "A key you cannot hold yet is still written down.",
        "wayin.rule.time": "No lock here is shortened by time. Nothing here counts down.",
        "wayin.state.locked": "LOCKED",
        "wayin.state.open": "OPEN",
        "wayin.title": "THE WAY IN",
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
