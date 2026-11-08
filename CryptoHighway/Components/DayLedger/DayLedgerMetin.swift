//
//  DayLedgerMetin.swift
//  CryptoHighway
//
//  GÜN DEFTERİNİN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-11).
//
//  ═══ NİYE AYRI TABLO ══════════════════════════════════════════════════════
//  `Localizable.strings` iki dilde de kardeş hatların elinde; aynı dosyada
//  kapışan iki hattan kaybeden SESSİZ oluyor (26 anahtarın iz bırakmadan
//  kaybolduğu ölçüldü). Bu yüzey KENDİ tablosunu taşır (`DayLedger.strings`)
//  — `TallyMetin` · `SicilMetin` · `ParallelLanesMetin` ile aynı kanon.
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ: o yalnız `Localizable`a bakar ve
//    bulamayınca HAM ANAHTARI ekrana basar.
//
//  ═══ YEDEK BİR AYNADIR, İKİNCİ BİR GERÇEK DEĞİL ══════════════════════════
//  `enYedek` EN gövdeyi taşır; tablo bundle'a hiç ulaşmazsa ekranda anahtar
//  adı değil DOĞRU İNGİLİZCE görünür.
//
//  ═══ DİL SINIFI ═══════════════════════════════════════════════════════════
//  · `dayLedger.mantra` [K] — doktrin damgası ÇEVRİLMEZ; TR tablosunda da
//    aynen EN durur (nöbet bunu birebir denetler).
//  · SAHTE ACİLİYET YASAK: "00:00 UTC" bir ROTASYON BEYANIDIR, geri sayım
//    değildir.
//
import Foundation

enum DayLedgerMetin {
    static let tablo = "DayLedger"

    /// EN KANONİK GÖVDE — `en.lproj/DayLedger.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "dayLedger.a11y.calendarDay": "%1$@ — %2$@.",
        "dayLedger.a11y.none": "%1$@: nothing written yet today.",
        "dayLedger.a11y.plain": "%1$@: %2$@. No cap on this one.",
        "dayLedger.a11y.quota": "%1$@: %2$d of %3$d used today.",
        "dayLedger.a11y.quotaFull": "%1$@: today's quota is full at %2$d. Your runs still count.",
        "dayLedger.a11y.rowInfo": "Explain this row. Opens where the number comes from and which clock it answers to.",
        "dayLedger.calendar.missed": "MISSED — you did not play on this day. It is written here because the ledger writes what happened. Your streak restarted at one. The permanent layer below did not move.",
        "dayLedger.calendar.missedTag": "MISSED",
        "dayLedger.calendar.today": "TODAY",
        "dayLedger.calendar.written": "WRITTEN",
        "dayLedger.cap.counts": "A cap counts events, not points. During a 2x window each event is worth double, and the cap stays exactly where it was.",
        "dayLedger.clock.day": "Turns at 00:00 UTC.",
        "dayLedger.clock.permanent": "This layer has no clock. It has never reset.",
        "dayLedger.clock.season": "Turns at the season's end date. That date was written once and is never moved.",
        "dayLedger.clock.week": "Turns Monday 00:00 UTC.",
        "dayLedger.day.capFull": "FULL FOR TODAY — %1$@, %2$d of %3$d.",
        "dayLedger.day.capFull.hxp": "Your runs still count: score, Virtual $ and drop are untouched. Only HXP waits for the next day, which opens at 00:00 UTC.",
        "dayLedger.day.closed": "DAY CLOSED. Today's work was offered to four permanent counters: longest streak, longest chain, peak effort, sealed ranks. Whatever passed its record kept it.",
        "dayLedger.empty": "NOTHING WRITTEN YET TODAY. The ledger fills from what you do: a chain, a drop, a trade. It has nothing to sell you and nothing to press you with. Come back after one round.",
        "dayLedger.info.source": "This number is read from the server, not counted on your phone.",
        "dayLedger.intro": "Everything you spent today, written down: which right you used, how much of it is left, which clock it answers to, and which layer answers to none.",
        "dayLedger.lore": "A ledger is not a scoreboard. A scoreboard tells you where you stand against everyone else; a ledger tells you what you actually spent. Three of these clocks will turn without asking you: the day at midnight, the week on Monday, the season on a date that was set before you arrived and will not be moved for anyone. The fourth clock does not exist. What you put in the permanent layer is not held there by a timer, a subscription, or a promise — it is held there because you did it, on a day that has already ended. The ledger keeps no secrets, sells no shortcuts, and never asks you to be quicker than you are. It only writes down what happened, and one day the writing is long enough to read.",
        "dayLedger.mantra": "FOUR CLOCKS TURN. ONE DOES NOT.",
        "dayLedger.permanent.claim": "PERMANENT — this layer has no clock and has never reset. A day you did not play cannot lower it, and there is nothing on sale that can raise it.",
        "dayLedger.rhythm.day": "DAY",
        "dayLedger.rhythm.permanent": "PERMANENT",
        "dayLedger.rhythm.season": "SEASON",
        "dayLedger.rhythm.week": "WEEK",
        "dayLedger.row.gun.hxp.arena": "Arena bout",
        "dayLedger.row.gun.hxp.dusus": "LFA drop",
        "dayLedger.row.gun.hxp.giris": "Daily login",
        "dayLedger.row.gun.hxp.omegatsu": "Omegatsu complete",
        "dayLedger.row.gun.hxp.takas": "Market trade",
        "dayLedger.row.gun.zincir": "Chain today",
        "dayLedger.row.hafta.siralama": "Weekly standing",
        "dayLedger.row.kalici.enUzunSeri": "Longest streak",
        "dayLedger.row.kalici.enUzunZincir": "Longest chain",
        "dayLedger.row.kalici.enYuksekAps": "Peak effort",
        "dayLedger.row.kalici.muhurler": "Sealed ranks",
        "dayLedger.row.sezon.serit": "Season track",
        "dayLedger.title": "THE DAY LEDGER",
        "dayLedger.row": "The Day Ledger",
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
