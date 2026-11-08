//
//  SeferMetin.swift
//  CryptoHighway
//
//  SEFER'İN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-12).
//
//  ⚠ ORAN, EŞİK VE PENCERE BU TABLODA YOKTUR: onlar sunucunun katalogundan
//    gelir (`GET /sefer/durum`). Bu tablo yalnız ADLARI ve LORE'u taşır.
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ — yalnız `Localizable`a bakar.
//
import Foundation

enum SeferMetin {
    static let tablo = "Sefer"

    /// EN KANONİK GÖVDE — `en.lproj/Sefer.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "sefer.a11y.returned": "Returned. %@ from tier, streak and rank.",
        "sefer.a11y.send": "Send it out. It leaves your loadout until it returns.",
        "sefer.a11y.slot.away": "On the road. Back at %@.",
        "sefer.backAt": "BACK AT",
        "sefer.breakdown.base": "BASE RATE",
        "sefer.breakdown.rank": "RANK",
        "sefer.breakdown.streak": "STREAK",
        "sefer.breakdown.tier": "TIER",
        "sefer.calibration.KALIBRASYON_0.lore": "The road is open. Nothing has been tuned yet.",
        "sefer.calibration.KALIBRASYON_0.name": "UNCALIBRATED",
        "sefer.calibration.KALIBRASYON_1.lore": "Fifty chains and the money you already earned. Gold buys none of it.",
        "sefer.calibration.KALIBRASYON_1.name": "THE FIRST THRESHOLD",
        "sefer.calibration.KALIBRASYON_2.lore": "The middle is where the counter stops moving on its own.",
        "sefer.calibration.KALIBRASYON_2.name": "THE MIDDLE OF THE LOOP",
        "sefer.calibration.KALIBRASYON_3.lore": "Four hundred chains. The rate stops here; the proof does not.",
        "sefer.calibration.KALIBRASYON_3.name": "THE LONG PATIENCE",
        "sefer.calibration.error.top": "Calibration is at its top rung.",
        "sefer.calibration.error.windowOpen": "A calibration window is already open. Only chains move it now.",
        "sefer.calibration.goldReject": "Gold does not move this counter. Chains do.",
        "sefer.calibration.invest": "PUT IN %@",
        "sefer.calibration.rungUp": "The rate stands at %@ per hour now.",
        "sefer.calibration.title": "CALIBRATION",
        "sefer.claim": "TAKE WHAT IT PAID",
        "sefer.cost.header": "WHAT YOU GIVE UP",
        "sefer.empty": "Nothing to send out yet. The road takes only what you won — gear dropped in LFA, or gear the board paid you.",
        "sefer.empty.cta": "ENTER LFA",
        "sefer.mantra": "It only pays while it is gone.",
        "sefer.mantra.calibration": "The counter does not answer to gold. It answers to chains.",
        "sefer.mantra.cost": "A thing you can spare was never a cost.",
        "sefer.rate.perHour": "%@/h",
        "sefer.reject.bought": "Bought gear does not go out. Only what you won.",
        "sefer.reject.notGear": "The road takes only gear.",
        "sefer.reject.spent": "Spent items do not go out. The road takes only gear.",
        "sefer.reject.unknown": "Its origin is not on record. The road takes only what you won.",
        "sefer.returned.title": "RETURNED",
        "sefer.road.UZAK_YOL.lore": "Twelve hours — the whole ceiling. Nothing you own covers the gap.",
        "sefer.road.UZAK_YOL.name": "FAR ROAD",
        "sefer.road.UZUN_YOL.lore": "Eight hours. You will finish a session missing it, and still finish.",
        "sefer.road.UZUN_YOL.name": "LONG ROAD",
        "sefer.road.YAKIN_YOL.lore": "Four hours without it. Long enough to feel the hand go light.",
        "sefer.road.YAKIN_YOL.name": "NEAR ROAD",
        "sefer.road.opens": "Opens on day %d of your streak.",
        "sefer.send": "SEND IT OUT",
        "sefer.slot.1.name": "FIRST SLOT",
        "sefer.slot.1.opens": "Open on the first day of your streak.",
        "sefer.slot.2.name": "SECOND SLOT",
        "sefer.slot.2.opens": "Open once the daily board has paid you — rank 25 or better.",
        "sefer.slot.3.name": "THIRD SLOT",
        "sefer.slot.3.opens": "Open at the middle of the loop.",
        "sefer.slot.away": "OUT",
        "sefer.title": "THE OUTBOUND",
        "sefer.row": "The Outbound",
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

    /// ÇOĞUL (Blok 178, Server `SEFER_COGUL`): `Sefer.stringsdict` — sayı sona eklenen Int.
    /// `donusAlt` / `kalibrasyonSayac` EN yedekte yok (tekilsiz eski metin olurdu, en_cogul E5).
    static func cogul(_ key: String, _ args: CVarArg...) -> String { AppLocale.cogul(tablo: tablo, key, args) }
}
