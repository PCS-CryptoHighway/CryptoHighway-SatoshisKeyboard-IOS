//
//  DurustSeri.swift
//  CryptoHighway
//
//  KIRIK SERİ SAYI GÖSTERMEZ — tek kural, tek yer (2026-09-13).
//
//  ═══ NİYE VAR ══════════════════════════════════════════════════════════════
//  SERİ ekranı simülatörde açıldı (`karne/probe/streak.png`) ve kart kendisiyle
//  çelişiyordu:
//
//      1
//      DAY STREAK
//      Streak broken — restart today
//
//  Aynı kart hem *"bir günlük serin var"* hem *"serin kırıldı"* diyordu.
//
//  SEBEP — İKİ AYRI ALAN: kahraman sayı `currentStreak`i HAM okuyor, faz ise
//  `lastActiveDate`ten hesaplanıyor. Sunucu seriyi BİR SONRAKİ OYUNA KADAR
//  sıfırlamıyor; yani seri fiilen ölmüşken sayaç BAYAT kalıyor.
//
//  ⚠ AYNI KUSUR İKİ YERDE: üst şerit de (`TopNavigatorBar`) aynı ham alanı
//    okuyor ve "STREAK 1d" yazıyordu. Kuralı iki yere yazmak onu bir gün
//    ayrıştırırdı — bu yüzden karar BURADA, tek yerde.
//
//  ⚠ SAYIYI SIFIRLAMAK VERİ UYDURMAK DEĞİLDİR: sunucunun sayacına
//    DOKUNULMAZ. Yalnız GÖSTERİM dürüstleşir — kırık bir seriyi sayıyla
//    göstermek, oyuncuya sahip olmadığı bir şeyi göstermektir. Sıfırda
//    ZERO LAW devreye girer ve rakam yerine "DAY ONE" yazılır.
//
import Foundation

enum DurustSeri {
    /// Serinin OYUNCUYA GÖSTERİLECEK hâli.
    ///
    /// - Parameters:
    ///   - sayac: sunucunun `currentStreak` alanı (ham, bayat olabilir).
    ///   - sonAktifISO: sunucunun `lastActiveDate` alanı (ISO-8601, olmayabilir).
    /// - Returns: seri KIRIKSA 0, değilse sayacın kendisi.
    static func gosterilecek(sayac: Int, sonAktifISO: String?) -> Int {
        kirikMi(sonAktifISO: sonAktifISO) ? 0 : max(0, sayac)
    }

    /// Seri kırık mı — gün farkı SUNUCUNUN takviminden (UTC) okunur.
    ///
    /// ⚠ Tarih YOKSA kırık DEMEZ: bilinmeyen bir şeyi "kırık" saymak da bir
    ///   uydurmadır. Tarihsiz durum sayacın kendisine bırakılır.
    static func kirikMi(sonAktifISO: String?) -> Bool {
        guard let s = sonAktifISO, let tarih = tarihCoz(s) else { return false }
        return DayClock.utcDayDifference(from: tarih) >= 2
    }

    /// ISO-8601 — kesirli saniyeli ve kesirsiz iki biçim de kabul edilir.
    /// (Emsal: `ProvingDususKopru`; sunucu iki biçimi de gönderebiliyor.)
    private static func tarihCoz(_ s: String) -> Date? {
        if let d = isoKesirli.date(from: s) { return d }
        return isoDuz.date(from: s)
    }

    private static let isoKesirli: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private static let isoDuz = ISO8601DateFormatter()
}
