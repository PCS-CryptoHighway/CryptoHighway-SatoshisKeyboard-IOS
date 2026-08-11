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

    // ── UTC GÜN FARKI — sunucunun saydığı gibi saymak ────────────────────
    //
    // K1 (2026-08-12): `StreakHubView.computeActivityPhase` gün farkını
    // `Calendar(identifier: .gregorian)` ile hesaplıyordu — o CİHAZIN YEREL
    // saat dilimini kullanır. Sunucu ise günü **00:00 UTC**'de kesiyor
    // (`mission.progress.service.ts` `getToday()` → `Date.UTC(y,m,d)`).
    // Türkiye'de aradaki fark 3 saat ve iki yönde de YANLIŞ cevap üretiyordu:
    //
    //   • Oyuncu 23:00 TRT'de oynadı, 01:00 TRT'de açtı.
    //     Cihaz: iki farklı yerel gün → "Play today to keep your streak".
    //     Sunucu: aynı UTC günü, ZATEN aktif. → gereksiz görev.
    //
    //   • Oyuncu 02:00 TRT'de oynadı (UTC'de DÜN), 10:00 TRT'de açtı.
    //     Cihaz: aynı yerel gün → **"Active today"**.
    //     Sunucu: dün aktif, bugün DEĞİL → seri RİSK ALTINDA.
    //     → Oyuncu güvenip oynamaz ve SERİSİNİ KAYBEDER.
    //
    // İkinci vaka oyunun tek satın alınamayan eksenini bir UI hatasıyla
    // sildiriyor. Gün farkı artık sunucuyla AYNI takvimden okunur.

    /// Sunucunun kestiği gibi: iki anın kaç UTC günü ayrı olduğu.
    /// Negatif dönebilir (gelecekteki tarih) — çağıran karar verir.
    static func utcDayDifference(from past: Date, to now: Date = Date()) -> Int {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        let a = utc.startOfDay(for: past)
        let b = utc.startOfDay(for: now)
        return utc.dateComponents([.day], from: a, to: b).day ?? 0
    }
}
