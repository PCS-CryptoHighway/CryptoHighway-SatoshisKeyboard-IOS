//
//  RecordHallMetin.swift
//  CryptoHighway
//
//  KAYIT SALONUNUN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-11).
//
//  ═══ NİYE AYRI TABLO ══════════════════════════════════════════════════════
//  `Localizable.strings` iki dilde de kardeş hatların elinde; aynı dosyada
//  kapışan iki hattan kaybeden SESSİZ oluyor. Bu yüzey KENDİ tablosunu taşır
//  (`RecordHall.strings`) — `TallyMetin` · `SicilMetin` · `DayLedgerMetin` ile
//  aynı kanon.
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ: o yalnız `Localizable`a bakar ve
//    bulamayınca HAM ANAHTARI ekrana basar.
//
//  ═══ YEDEK BİR AYNADIR, İKİNCİ BİR GERÇEK DEĞİL ══════════════════════════
//  `enYedek` EN gövdeyi taşır; tablo bundle'a hiç ulaşmazsa ekranda anahtar
//  adı değil DOĞRU İNGİLİZCE görünür.
//
import Foundation

enum RecordHallMetin {
    static let tablo = "RecordHall"

    /// Çoğul metin (`RecordHall.stringsdict`, iOS Blok 156): EN one/other, TR tek biçim.
    static func cogul(_ key: String, _ args: CVarArg...) -> String { AppLocale.cogul(tablo: tablo, key, args) }

    /// EN KANONİK GÖVDE — `en.lproj/RecordHall.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "recordhall.a11y.entry": "The Record Hall. Opens your rows, files and patterns.",
        "recordhall.a11y.file": "%1$@, power %2$d, %3$@. Opens the file.",
        "recordhall.a11y.lesson.open": "Session open.",
        "recordhall.a11y.lesson.taken": "Lesson taken.",
        "recordhall.a11y.pattern": "Pattern: %@. Double tap to open the session.",
        "recordhall.day.best": "BEST %@",
        "recordhall.day.chains": "%d CHAINS",
        "recordhall.day.peak": "PEAK %@ APS",
        "recordhall.entry.row": "THE RECORD HALL",
        "recordhall.entry.rule": "The run writes the row. Nothing you can buy adds one, and nothing removes one.",
        "recordhall.file.closed": "CLOSED",
        "recordhall.file.closingTick": "THE TICK THAT CLOSED IT",
        "recordhall.file.empty.body": "This file opens the first time a position is liquidated. It cannot be opened early, and nothing you can buy opens it.",
        "recordhall.file.empty.title": "NO FALL YET",
        "recordhall.file.ended.liquidation": "closed by the market, at the liquidation line",
        "recordhall.file.entry": "ENTRY",
        "recordhall.file.header": "THE FALL FILE",
        "recordhall.file.howItEnded": "HOW IT ENDED",
        "recordhall.file.liquidationLine": "LIQUIDATION LINE",
        "recordhall.file.none": "NONE SET",
        "recordhall.file.opened": "OPENED",
        "recordhall.file.pair": "PAIR",
        "recordhall.file.power": "POWER",
        "recordhall.file.pricePath": "THE PRICE PATH IS NOT DRAWN HERE. We do not store the price of your pair minute by minute, and we will not draw a line from somewhere else and call it yours. What is stored is exact, and it is all here.",
        "recordhall.file.sub": "Where you went in. Where the liquidation line was. Where you put your own line — or that you put none. And the tick that closed it.",
        "recordhall.file.yourLine": "YOUR LINE",
        "recordhall.file.yourTarget": "YOUR TARGET",
        "recordhall.intro": "Every chain you closed has a row here. The run writes it. Nothing you can buy adds one, and nothing removes one.",
        "recordhall.lesson.body": "LESSON TAKEN. The session is closed and the file keeps the mark. It pays nothing. It is not a reward; it is a record, and it does not come off.",
        "recordhall.lesson.header": "LESSON TAKEN",
        "recordhall.lesson.open": "SESSION OPEN",
        "recordhall.lesson.open.since": "SESSION OPEN · %d POSITIONS SINCE",
        "recordhall.lesson.takenOn": "TAKEN ON POSITION %d",
        "recordhall.lesson.written": "WRITTEN %@",
        "recordhall.lore": "The hall was not built to keep your best day. Your best day was already kept, and one number is a poor witness. The hall keeps the ordinary ones: the run that ended at forty, the position you opened without a line, the seven files that turned out to be the same file wearing seven dates. A record is not a trophy. It is the only thing that lets the next attempt begin with evidence instead of a guess. It is not sold here, and it never could be: it was measured off you, and it is only being handed back.",
        "recordhall.mantra": "Bring the file, not the feeling.",
        "recordhall.pattern.empty.days.body": "The pattern reads on the seventh day of return. Not because seven is special — because six days of reading is a habit and seven is a record.",
        "recordhall.pattern.empty.days.count": "%d OF 7 DAYS",
        "recordhall.pattern.empty.days.title": "SEVEN DAYS OF RETURN",
        "recordhall.pattern.empty.files.body": "A pattern needs seven. Six is a story, and a story will tell you whatever you already believe.",
        "recordhall.pattern.empty.files.count": "%d OF 7 FILES",
        "recordhall.pattern.empty.files.title": "NOT ENOUGH FILES",
        "recordhall.pattern.header": "THE PATTERN",
        "recordhall.pattern.heavyHand.body": "The power you carried into the falls was higher than the power you carried into the closes. The size chose the outcome before the market did.",
        "recordhall.pattern.heavyHand.session": "Next three positions: the same power on all three. Any power. The same one.",
        "recordhall.pattern.heavyHand.title": "HEAVY HAND",
        "recordhall.pattern.heldTooLong.body": "Your falls stayed open longer than your closes. Holding was not patience here; patience has a line and waiting does not.",
        "recordhall.pattern.heldTooLong.session": "One position today. Close it at your line, early or not at all.",
        "recordhall.pattern.heldTooLong.title": "HELD TOO LONG",
        "recordhall.pattern.noLine.body": "You opened without a line. The line still existed — it was drawn for you, at the liquidation price, by something that does not know you.",
        "recordhall.pattern.noLine.session": "Next position: set the line before you set the size.",
        "recordhall.pattern.noLine.title": "NO LINE",
        "recordhall.pattern.noTarget.body": "No target was set on these. A position with no exit above it can only end below it.",
        "recordhall.pattern.noTarget.session": "Next position: name the exit price out loud before you enter.",
        "recordhall.pattern.noTarget.title": "NO TARGET",
        "recordhall.pattern.none.body": "Seven files, and no single habit holds them together. That is also a reading: the loss is spread, not repeated.",
        "recordhall.pattern.none.title": "NO PATTERN IN THESE",
        "recordhall.pattern.samePair.body": "The files are different days and the same pair. You are not losing to the market. You are losing to one habit that happens to have a ticker.",
        "recordhall.pattern.samePair.session": "Next session: any pair but that one.",
        "recordhall.pattern.samePair.title": "SAME PAIR",
        "recordhall.pattern.session": "THE SESSION",
        "recordhall.pattern.sub": "Seven files make a pattern. The hall names the pattern and writes one session against it. The session is an assignment, not a setting.",
        "recordhall.row.date": "DATE",
        "recordhall.row.measured": "Measured by the server that ran it.",
        "recordhall.row.peakAps": "PEAK APS",
        "recordhall.row.score": "SCORE",
        "recordhall.rows.empty.body": "One chain writes the first one — about four seconds of play. There is nothing here to unlock and nothing here to wait for.",
        "recordhall.rows.empty.title": "NO ROWS YET",
        "recordhall.rows.header": "THE ROW",
        "recordhall.rows.sub": "One run, one row: the day, the score, the peak you reached. Measured by the server that ran it, not by the phone that showed it.",
        "recordhall.secondPass.body": "SECOND PASS. Run a day you already finished. It pays nothing the second time — the day was already paid, once, to the person you were then. What you get is the row.",
        "recordhall.secondPass.empty.body": "A day can be run again once it is behind you. Finish one first; the hall will keep it.",
        "recordhall.secondPass.empty.title": "NOTHING FINISHED YET",
        "recordhall.secondPass.extra": "SECOND PASS · +%d CHAINS",
        "recordhall.secondPass.finished": "FINISHED · %1$d OF %2$d",
        "recordhall.secondPass.header": "SECOND PASS",
        "recordhall.secondPass.notFinished": "%1$d OF %2$d CHAINS",
        "recordhall.secondPass.targetUnknown": "TARGET NOT ON FILE",
        "recordhall.title": "THE RECORD HALL",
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
