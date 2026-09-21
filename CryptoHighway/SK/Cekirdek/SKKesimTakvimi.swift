//
//  SKKesimTakvimi.swift
//  CryptoHighway · SK çekirdeği
//
//  KESİM TAKVİMİ — günün, haftanın ve ayın nerede kapandığı
//  =======================================================
//
//  Tabloların günü son kesimden bir sonraki 00:00 UTC'ye kadardır. Haftalık
//  tablolar Pazartesi 00:00 UTC'de, aylıklar ayın 1'inde kapanır.
//
//  Kaynak: `sk-prototype/src/sim/competition.ts` + `store.ts::utcDayKey`.
//
//  ⚠ SAAT DIŞARIDAN: hiçbir fonksiyon "şu an"ı kendi okumaz; hepsi verilen
//    `ms`e bakar. Aksi hâlde aynı girdi aynı çıktıyı vermezdi ve gün sınırı
//    test edilemezdi.
//
//  ⚠ `buildCutoffRecord` TAŞINMADI: ölçüldü, saf değil (12 saf olmayan modüle
//    bağlı — mağaza, fiyatlar, köprü, dört tablo). Saf olan takvim yarısı bu
//    dosyadır; kayıt kurma işi servis katmanıyla gelir.
//
import Foundation

public enum SKKesimTakvimi {

    public static let gunMs: Int = 86_400_000

    private static var utcTakvim: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()

    private static func parcalar(_ ms: Int) -> DateComponents {
        let d = Date(timeIntervalSince1970: Double(ms) / 1000)
        return utcTakvim.dateComponents([.year, .month, .day, .weekday], from: d)
    }

    /// Verilen anın UTC gün başı.
    public static func utcGunBasi(_ ms: Int) -> Int {
        var p = parcalar(ms)
        p.hour = 0; p.minute = 0; p.second = 0; p.nanosecond = 0
        let d = utcTakvim.date(from: p)!
        return Int((d.timeIntervalSince1970 * 1000).rounded(.toNearestOrAwayFromZero))
    }

    public static func sonrakiKesim(pencereBasi: Int) -> Int {
        utcGunBasi(pencereBasi) + gunMs
    }

    /// Haftalık tablo bu kesimde kapanır mı (Pazartesi 00:00 UTC)?
    public static func haftaKapaniyorMu(kesimAn: Int) -> Bool {
        // ⚠ `weekday` Pazar=1'dir; JS `getUTCDay()` Pazar=0. Pazartesi ikisinde
        //   de ayrı sayı: JS'te 1, Foundation'da 2. Çevrim burada yazılı ki
        //   "Pazartesi" iki dünyada aynı gün olsun.
        kesimAn == utcGunBasi(kesimAn) && (parcalar(kesimAn).weekday ?? 0) == 2
    }

    public static func ayKapaniyorMu(kesimAn: Int) -> Bool {
        kesimAn == utcGunBasi(kesimAn) && (parcalar(kesimAn).day ?? 0) == 1
    }

    private static func isoGun(_ ms: Int) -> String {
        let p = parcalar(ms)
        return String(format: "%04d-%02d-%02d", p.year!, p.month!, p.day!)
    }

    /// `2026-09-21` — UTC gün anahtarı.
    public static func gunAnahtari(_ ms: Int) -> String { isoGun(ms) }

    /// Haftanın Pazartesi'si (`2026-09-21`).
    public static func haftaAnahtari(_ ms: Int) -> String {
        let gun = utcGunBasi(ms)
        let jsGun = ((parcalar(gun).weekday ?? 1) - 1)   // Foundation → JS (Pazar=0)
        let haftaninGunu = (jsGun + 6) % 7               // Pazartesi = 0
        return isoGun(gun - haftaninGunu * gunMs)
    }

    /// `2026-09` — ay anahtarı.
    public static func ayAnahtari(_ ms: Int) -> String {
        let p = parcalar(ms)
        return String(format: "%04d-%02d", p.year!, p.month!)
    }
}
