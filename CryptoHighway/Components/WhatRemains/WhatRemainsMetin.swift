//
//  WhatRemainsMetin.swift
//  CryptoHighway
//
//  WHAT REMAINS'İN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-11).
//
//  ⚠ BU TABLO YALNIZ ÇERÇEVEYİ TAŞIR. Basamak ADLARI, SATIRLARI ve ÖDÜL
//    miktarları SUNUCUNUN katalogundan gelir (`GET /ledger` → `katalog`);
//    istemci eşik/ödül UYDURMAZ. İki yerde yazılan bir eşik bir gün ayrışır
//    ve o gün hangisinin yalan söylediği görünmez.
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ — yalnız `Localizable`a bakar ve
//    bulamayınca ham anahtarı ekrana basar.
//
import Foundation

enum WhatRemainsMetin {
    static let tablo = "WhatRemains"

    /// Çoğul metin (`WhatRemains.stringsdict`, iOS Blok 156): EN one/other, TR tek biçim.
    static func cogul(_ key: String, _ args: CVarArg...) -> String { AppLocale.cogul(tablo: tablo, key, args) }

    /// EN KANONİK GÖVDE — `en.lproj/WhatRemains.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "whatRemains.a11y.claim": "Take this rung. Reward: %@ gold.",
        "whatRemains.a11y.counter.CHAINS": "Chains, lifetime total: %@. This number never resets.",
        "whatRemains.a11y.counter.DEEPEST_CHAIN": "Deepest chain: %@. A peak — it only rises.",
        "whatRemains.a11y.counter.PEAK_COMBO": "Peak combo: %@. A peak — it only rises.",
        "whatRemains.claim.cta": "TAKE IT",
        "whatRemains.counter.CHAINS": "CHAINS",
        "whatRemains.counter.DEEPEST_CHAIN": "DEEPEST CHAIN",
        "whatRemains.counter.LONGEST_WATCH": "LONGEST WATCH",
        "whatRemains.counter.PEAK_COMBO": "PEAK COMBO",
        "whatRemains.empty": "NOT YET — the third clock has nothing yet. One chain starts it, and nothing takes it back.",
        "whatRemains.lore.1": "Two clocks run under this game and both of them forget.",
        "whatRemains.lore.2": "The day forgets at midnight. The week forgets on the seventh turn.",
        "whatRemains.lore.3": "This page is the third clock. It has no hands and it does not turn.",
        "whatRemains.lore.4": "It only holds what you already did, in the order you did it.",
        "whatRemains.lore.5": "Nothing here can be bought, shortened, frozen or paid back later.",
        "whatRemains.lore.6": "That is not a rule against you. That is the only reason it is worth anything.",
        "whatRemains.mantra": "MIDNIGHT TAKES THE DAY. IT DOES NOT TAKE THIS.",
        "whatRemains.rung.CHAINS_1000.title": "THE FOURTH DIGIT",
        "whatRemains.rung.CHAINS_16000.title": "STILL HERE",
        "whatRemains.rung.CHAINS_250.title": "THE DAY RESETS, THIS DOES NOT",
        "whatRemains.rung.CHAINS_4000.title": "NO ONE ASKED YOU TO",
        "whatRemains.rung.CHAINS_50.title": "THE HAND LEARNS",
        "whatRemains.section.counters": "WHAT IT HOLDS",
        "whatRemains.section.rungs": "WHAT IT PAYS",
        "whatRemains.state.guest": "The count keeps running on a guest account. The reward needs a linked one.",
        "whatRemains.state.locked": "Not reached yet.",
        "whatRemains.state.ready": "Reached. Yours to take.",
        "whatRemains.state.taken": "TAKEN",
        "whatRemains.state.taking": "Taking…",
        "whatRemains.title": "WHAT REMAINS",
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
