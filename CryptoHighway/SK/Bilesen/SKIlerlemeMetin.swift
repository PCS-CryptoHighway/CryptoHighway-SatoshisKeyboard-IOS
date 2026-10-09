//
//  SKIlerlemeMetin.swift
//  CryptoHighway · Satoshi's Keyboard · SK Streak sayfasının METİN KAPISI (sk-streak-anatomi)
//
//  Kendi tablosu `Localization/{en,tr}.lproj/SKIlerleme.strings` (emsal
//  `SKM4Metin` · `SKKabukMetin`): aynalı `sk.*` anahtarlarının evi Server'dır
//  ve iOS'ta elle değişmez; bu sayfanın yerli cümleleri aynaya girmez.
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ — yalnız `SKIlerlemeMetin.t` ile okunur.
//  EN gövde tabloyla BİREBİR (`sk_streak_anatomi_guard` A7).
//
//  Dil (KARAR 60/64): rol adı iki dilde "Daily Streak"; TR cümlede "Streak"
//  özel ad, ek kesme işaretiyle; "seri" bu rolde 0. Council TR'de Konsey
//  (çip `sk.cip.council`).
//

import Foundation

enum SKIlerlemeMetin {
    static let tablo = "SKIlerleme"

    /// Çoğul metin (`SKIlerleme.stringsdict`, iOS Blok 156): EN one/other, TR tek biçim.
    static func cogul(_ key: String, _ args: CVarArg...) -> String { AppLocale.cogul(tablo: tablo, key, args) }

    /// EN KANONİK GÖVDE — `en.lproj/SKIlerleme.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "ilerleme.streak.etiket": "DAILY STREAK",
        "ilerleme.streak.gun": "Day %d",
        "ilerleme.cumle.tutuldu": "Kept today. Tomorrow's first position pays %d gold.",
        "ilerleme.cumle.koru": "Open one position before %@ to keep it: %@ left.",
        "ilerleme.cumle.basla": "Open one position today to start a streak.",
        "ilerleme.cumle.council": "Winning isn't required. The same streak decides the council seats.",
        "ilerleme.adimlar.baslik": "YOUR FIRST STEPS",
        "ilerleme.adimlar.ilerleme": "%d OF %d DONE",
        "ilerleme.adimlar.dene": "TRY 5 MIN",
        "ilerleme.adimlar.bitti": "All done. Your quests and your first week keep going from here.",
        "ilerleme.adimlar.bitti.sebep": "Every step on the path is done; the daily quests and the streak carry on.",
        "ilerleme.adimlar.bitti.kapi": "DAILY QUESTS",
        "ilerleme.adimlar.yok": "No step of the path is open on this server yet.",
        "ilerleme.gold.baslik": "DAILY GOLD",
        "ilerleme.gold.gun": "DAY %d",
        "ilerleme.gold.al": "CLAIM %d GOLD",
        "ilerleme.gold.alindi": "CLAIMED TODAY",
        "ilerleme.gold.oyna": "Play once today, then claim.",
        "ilerleme.gold.dipnot": "gold is off-chain: the streak never touches KEYS emission or the H2O treasury.",
        "ilerleme.takvim.baslik": "LAST 28 DAYS",
        "ilerleme.takvim.ozet": "%d kept, %d not kept, %d not measured",
        "ilerleme.takvim.kapsam": "The game server counts days from %@; earlier ones show —.",
        "ilerleme.taslar.baslik": "MILESTONES",
        "ilerleme.taslar.gun": "Day %d",
        "ilerleme.taslar.odul": "Streak cosmetic · badge",
        "ilerleme.taslar.envanterde": "In your inventory",
        "ilerleme.hafta.baslik": "THE FIRST WEEK",
        "ilerleme.hafta.gun": "DAY %d",
        "ilerleme.hafta.sayilmiyor": "not counted on the game server yet",
        "ilerleme.bildirim.baslik": "NOTIFICATIONS",
        "ilerleme.bildirim.acik": "On",
        "ilerleme.bildirim.kapali": "Off",
        "ilerleme.bildirim.sorulmadi": "Not asked yet",
        "ilerleme.hata.gunKapandi": "That day is over. Tomorrow's claim opens at the reset.",
        "ilerleme.hata.oynanmadi": "Play once today first.",
        "ilerleme.hata.zatenAlindi": "Already claimed today.",
        "ilerleme.hata.ulasilamadi": "Could not reach the server.",
    ]

    static func t(_ key: String) -> String { SKM4Metin.coz(key, tablo: tablo, yedek: enYedek) }

    static func t(_ key: String, _ args: CVarArg...) -> String {
        TurkceSayiEki.bicimle(t(key), args, dil: AppLocale.code)
    }
}
