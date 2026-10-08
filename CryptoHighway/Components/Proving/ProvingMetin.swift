//
//  ProvingMetin.swift
//  CryptoHighway
//
//  SINANMA DEFTERİ'NİN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-12).
//
//  ⚠ SAYI BU TABLODA YOKTUR: oran, deneme sayısı ve bant SUNUCUDAN gelir
//    (`GET /refinement/proving`). Bu tablo yalnız CÜMLEYİ taşır. Bir sayıyı
//    burada tutmak, defterin tek işini — gösterileni DEĞİŞTİRMEDEN saklamak —
//    ikinci bir kaynağa bölerdi.
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ — yalnız `Localizable`a bakar. Tablo
//    ayrıdır çünkü `Localizable.strings`e paralel yazım bir turda 26 anahtar
//    kaybettirdi (yarış, sessiz).
//
//  ⚠ BU DOSYA ÜRETİLİR: `en.lproj/Proving.strings` tek kaynaktır ve yedek
//    ondan türetilir. Elle yazılan bir yedek bir hafta içinde ayrışır ve
//    oyuncu iki farklı cümle görür.
//
import Foundation

enum ProvingMetin {
    static let tablo = "Proving"

    /// EN KANONİK GÖVDE — `en.lproj/Proving.strings` ile BİREBİR aynıdır.
    /// Cihazda tablo bulunamazsa oyuncu anahtar adı DEĞİL cümle görür.
    static let enYedek: [String: String] = [
        "proving.correction.rate": "You committed at %1$d%%. The same item reaches 100%% with an equal-level sacrifice and %2$d boost scrolls — the preview says so before you pay.",
        "proving.correction.threshold": "The threshold was crossed by %@. The next one is set, not guessed: widen the distance or cut the size.",
        "proving.correction.title": "THE CORRECTION",
        "proving.empty.body": "Nothing has gone wrong yet — and that is a fact about the ladder, not about you. Below Paragon every reforge is announced at 100% and answered at 100%. The first line waits at the first rate under 100.",
        "proving.empty.falls": "No falls recorded. A position that closes at your own hand is not a fall and is not written here.",
        "proving.file.drift": "How far past it went: %@",
        "proving.file.ended": "What ended it: %@",
        "proving.file.threshold": "The threshold you were shown: %@",
        "proving.file.title": "THE FILE",
        "proving.foot.daraltilmis": "Shown %1$d%% · yours %2$d%% · %3$d attempts. ±%4$d points.",
        "proving.foot.ham": "%1$d attempts · %2$d answered. Too few to average — a percentage here would be noise, not a measurement.",
        "proving.foot.kanit": "Shown %1$d%% · yours %2$d%% · %3$d attempts. ±%4$d points — this is evidence now, not an impression.",
        "proving.foot.okuma": "Shown %1$d%% · yours %2$d%% · %3$d attempts. At this count the reading carries ±%4$d points.",
        "proving.foot.scope": "Falls are listed but not averaged here: a liquidation threshold is a price, not a rate. Two scales do not share one average.",
        "proving.foot.sicil": "Shown %1$d%% · yours %2$d%% · %3$d attempts. ±%4$d points.",
        "proving.foot.title": "SHOWN AND YOURS",
        "proving.kind.attempt": "ATTEMPT",
        "proving.kind.fall": "FALL",
        "proving.mantra.count": "Four attempts is weather. Nineteen is a reading. Seventy-three is evidence.",
        "proving.mantra.line": "A line is written by risk, not by loss.",
        "proving.mantra.rate": "The rate was shown before it was paid. This page only checks that the two agree.",
        "proving.opened.on": "This ledger opened on %@. Nothing before that date was recorded, so nothing before it is shown.",
        "proving.result.answered": "ANSWERED",
        "proving.result.unanswered": "DID NOT ANSWER",
        "proving.row.attempt": "%1$@ · shown %2$d%% · %3$@ burned · %4$@",
        "proving.row.fall": "%1$@ · threshold %2$@ · closed at %3$@ · %4$@",
        "proving.subtitle": "Every attempt and every fall, in the numbers you were shown.",
        "proving.title": "THE PROVING",
        "proving.why.small": "At a shown rate of %1$d%%, four attempts end with nothing answered about one time in three. That is the rate working, not failing.",
        "reckoning.line.outcome.liquidation": "THE MARKET CLOSED IT",
        "reckoning.line.outcome.stop": "YOUR OWN LEVEL HELD",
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
