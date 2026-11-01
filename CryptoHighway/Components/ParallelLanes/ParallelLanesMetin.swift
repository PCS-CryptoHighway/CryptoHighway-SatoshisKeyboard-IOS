//
//  ParallelLanesMetin.swift
//  CryptoHighway
//
//  HIGH WATER'IN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-11).
//
//  ═══ NİYE AYRI TABLO ══════════════════════════════════════════════════════
//  `Localizable.strings` iki dilde de kardeş hatların elinde ve aynı dosyada
//  kapışan iki hattan kaybeden SESSİZ oluyor (`SicilMetin` künyesi 26 anahtarın
//  iz bırakmadan kaybolduğunu ölçtü). Bu yüzey KENDİ tablosunu taşır
//  (`ParallelLanes.strings`) — `TallyMetin` · `SicilMetin` ile aynı kanon.
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ: o yalnız `Localizable`a bakar ve
//    bulamayınca HAM ANAHTARI ekrana basar (2026-09-10 ölçümü, `sicil.title`).
//
//  ═══ YEDEK BİR AYNADIR, İKİNCİ BİR GERÇEK DEĞİL ══════════════════════════
//  `enYedek` EN gövdeyi taşır; tablo bundle'a hiç ulaşmazsa ekranda anahtar
//  adı değil DOĞRU İNGİLİZCE görünür.
//
//  ═══ DİL SINIFI ═══════════════════════════════════════════════════════════
//  · `highwater.mantra` ve `highwater.mantra.earnedby` [K] — kazanılmış mantra
//    ÇEVRİLMEZ ve TR tablosunda BİLEREK yoktur; çözücü EN yedeğe düşer.
//  · "LANE" sözcüğü bu tabloda YASAKTIR: o, satın alınan Highway Pass
//    şeridinin adıdır. Kazanılan tahta "board" der.
//
import Foundation

enum ParallelLanesMetin {
    static let tablo = "ParallelLanes"
    /// Çoğul metin (`ParallelLanes.stringsdict`, E8 triyajı 2026-11-01): EN one/other, TR tek biçim.
    static func cogul(_ key: String, _ args: CVarArg...) -> String { AppLocale.cogul(tablo: tablo, key, args) }

    /// EN KANONİK GÖVDE — `en.lproj/ParallelLanes.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "boards.a11y.me": "Your row. Rank %1$d, score %2$@.",
        "boards.dark": "One board is still dark. We are not counting it, we are not selling early access to it, and we are not pretending it is full.",
        "boards.dark.line": "This board is not open yet. It is not counted, and it is not sold.",
        "boards.empty": "THIS BOARD IS NOT FULL YET. Your rank is never padded, no one fake can stand above you, and nothing that is not a player can take a reward. An empty row is a shelf waiting, not an error.",
        "boards.enter.lfa": "One finished run puts your row here.",
        "boards.enter.market": "One closed position puts your row here.",
        "boards.enter.streak": "Coming back tomorrow puts your row here.",
        "boards.header": "THE SAME WORK, MEASURED MORE THAN ONE WAY",
        "boards.info": "Being last on one board is not a verdict. It is one measurement. Change the measure and the same session tells a different truth — both are true.",
        "boards.me.notyet": "You are not on this board yet. %@",
        "boards.noreward.info": "Some boards pay nothing. That is not an oversight: the streak board measures whether you came back, and paying you for that would change why you came back.",
        "boards.reward.inside": "You are inside the reward range. It is settled when the period closes.",
        "boards.reward.none": "No reward on this board. The rank here is a mirror, not a prize.",
        "boards.reward.places": "%d PLACES TO THE REWARD RANGE",
        "boards.reward.taps": "%d TICKS TO THE ROW THAT HOLDS THE LINE",
        "highwater.a11y.rung": "%1$@. Now %2$@, next %3$@, %4$@ to go.",
        "highwater.empty": "NOTHING MEASURED YET. The first rung is one run away, and it is the cheapest rung you will ever pay for. There is nothing here to buy.",
        "highwater.empty.cta": "CUT THE FIRST LINE",
        "highwater.lore": "A high water mark is not a memory. It is a line someone cut into the stone at the exact height the water reached, on the day it reached it, so that no one would have to argue about it later. The water always goes back down. The line does not. This hall is that stone: five measures, each one a different way of asking how far you got, none of them able to disagree with the others because none of them measure the same thing. You will be last in one of them. You will be first in another on the same day, from the same session, with the same hands. Neither number is a lie, and neither one is the whole of you. The only thing the stone refuses to do is come back down.",
        "highwater.mantra": "No one can take a number you already reached. — The Reader",
        "highwater.mantra.earnedby": "One rung on every measure",
        "highwater.measure.aps.desc": "Your fastest single second, measured only while Omegatsu is open. Rounded down: a peak you did not reach is not yours.",
        "highwater.measure.aps.title": "%d APS PEAK",
        "highwater.measure.chains.desc": "The most runs you finished back to back without breaking the series.",
        "highwater.measure.combo.desc": "The longest chain you held inside a single run before the window closed.",
        "highwater.measure.combo.title": "%d COMBO",
        "highwater.measure.plays.desc": "Every run you finished. This one only counts, and counting is enough.",
        "highwater.measure.watch.desc": "The longest watch you ever kept: days returned in a row, at your best. It does not fall when a streak does.",
        "highwater.measure.watch.title": "%d-DAY WATCH",
        "highwater.rung.next": "NOW %@ · NEXT %@ · %@ TO GO",
        "highwater.rung.notmeasured": "NOT MEASURED YET",
        "highwater.rung.top": "Top rung. There is no next number on this measure.",
        "highwater.subtitle": "Every number here is the highest you have ever reached. None of them can go down.",
        "highwater.title": "HIGH WATER",
        "highwater.twin": "This is your longest watch, not your current one. A broken streak changes the board. It does not change this.",
    ]

    /// Anahtarı UYGULAMA dilinde çözer — cihaz dili değil, oyuncunun SEÇTİĞİ dil.
    static func t(_ key: String) -> String {
        let yedek = enYedek[key] ?? key
        let cozulen = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: yedek, table: tablo)
        return cozulen.isEmpty ? yedek : cozulen
    }

    /// Biçimli metin (`%d` / `%@`). Ayrı ad — `t` ile aynı adı taşısaydı iki
    /// argümanlı çağrı belirsiz olurdu.
    static func tf(_ key: String, _ args: CVarArg...) -> String {
        TurkceSayiEki.bicimle(t(key), args, dil: AppLocale.code)
    }
}
