//
//  DayClock.swift
//  CryptoHighway
//
//  GÜN NE ZAMAN BİTİYOR — tek kaynak.
//
//  NEDEN VAR (2026-08-11, 43-ekran analizi + streak denetimi):
//  Streak oyunun **satın alınamayan** tek ekseni. Ama oyuncu günün ne zaman
//  kapandığını HİÇBİR EKRANDA göremiyordu. Sunucu günü `Date.UTC(...)` ile
//  kesiyor (`mission.progress.service.ts` `getToday`), yani gün **00:00 UTC**'de
//  bitiyor — Türkiye'de saat **03:00**. Gece 01:00'de oynayan oyuncu serisini
//  bir gün ileri yazdığını sanıyor, sonra kaybediyor ve NEDEN kaybettiğini
//  bilmiyor. Kaybın kendisi doktrinin parçası; kaybın SEBEBİNİN gizli olması
//  değil.
//
//  DÜRÜSTLÜK SÖZLEŞMESİ: burada oyuncuya kendi saatini SEÇTİRMİYORUZ (o bir
//  sunucu kararı ve ayrı bir karar kalemi). Yaptığımız tek şey, sunucunun
//  zaten uyguladığı kesim anını oyuncunun KENDİ SAAT DİLİMİNDE göstermek.
//  Yani bu dosya bir mekanik değiştirmez; **görünmeyen bir kuralı görünür kılar.**
//

import Foundation

enum DayClock {
    /// Sunucunun gün kesimi: her gün 00:00 UTC.
    /// Kaynak: `mission.progress.service.ts` `getToday()` → `Date.UTC(y, m, d)`.
    static func nextResetUTC(after now: Date = Date()) -> Date {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        let startOfUTCDay = utc.startOfDay(for: now)
        return utc.date(byAdding: .day, value: 1, to: startOfUTCDay) ?? now
    }

    /// Sıfırlamaya kalan süre.
    static func timeUntilReset(from now: Date = Date()) -> TimeInterval {
        max(0, nextResetUTC(after: now).timeIntervalSince(now))
    }

    /// Kesim anının oyuncunun KENDİ saat diliminde okunuşu — "03:00" gibi.
    /// Sabit bir dize değil: cihaz saat dilimi değişirse cevap da değişir.
    static func localResetClock(now: Date = Date(), locale: Locale = .current) -> String {
        let f = DateFormatter()
        f.locale = locale
        f.timeZone = .current
        f.setLocalizedDateFormatFromTemplate("jmm")
        return f.string(from: nextResetUTC(after: now))
    }

    /// "01:15:42" — geri sayım. Saniyede bir güncellenir (1 Hz); 120Hz bütçesine
    /// etkisi yoktur ve `repeatForever` KULLANMAZ.
    static func countdownText(from now: Date = Date()) -> String {
        let total = Int(timeUntilReset(from: now))
        return String(format: "%02d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60)
    }

    /// Kesime bir saatten az mı kaldı — "son pencere" vurgusu için.
    /// Uydurma aciliyet değil: gerçek ve ölçülebilir bir eşik.
    static func isFinalHour(from now: Date = Date()) -> Bool {
        timeUntilReset(from: now) <= 3600
    }
}
