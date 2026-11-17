//
//  SKGrafikEksenBicimi.swift
//  CryptoHighway · X360 (TF 2017 öncesi, 2026-11-17)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════════
//  Piyasa grafiğinin (`CandleStickGraph`) zaman ekseni biçimlerinde yerel yoktu: `Date.FormatStyle` CİHAZ bölgesini
//  izliyordu. 12 saatlik bölgede 21:34 «09:34» basıyordu (AM / PM yok, `amPM: .omitted`); ay adı uygulama diline değil
//  cihaza göreydi (denetim tur 11 § 5 · kuyruk X360).
//
//  ═══ KALIP (aynı rol, uygulamada var olan) ═══════════════════════════════════
//  Grafik zaman ekseninin öteki yüzeyi `TradingChart` (Pro · SK Terminal · Train grafikleri): Lightweight Charts 4.0.0
//  saat işaretini `hour12: false`, `hour` + `minute` «2-digit» basar; ay `short`, gün `numeric`; yerel uygulama dili
//  (`localization.locale = SKEksenJS.yerel(AppLocale.paraDili)` → «tr-TR» / «en-US»). Eksen saati iki dilde de 24
//  saatlik «21:34»; ay adı TR «Kas» / EN «Nov». Bu dosya aynı kalıbı Swift'te kurar: aynı yerel kimliği alır, saat
//  döngüsünü 0–23'e sabitler (cihazın 12 / 24 saat ayarı ve bölgesi biçimi değiştirmez).
//
//  ⚠ ÇİZİM: SwiftUI `Text(tarih, format:)` biçimin yerelini ORTAMIN yereliyle (cihaz bölgesi) ezer — cihazda ölçüldü
//  (en_US bölgesinde 00:18 «12:18»). Çağıran hazır metin basar: `Text(verbatim: bicim.format(tarih))`.
//
//  Saf blok: Foundation dışında bağımlılık yok (nöbet `x358_piyasa_kalan_guard` swiftc altında KOŞAR).
//

import Foundation

enum SKGrafikEksenBicimi {
    /// Uygulama dilinin yereli (`SKEksenJS.yerel` kimliği), saat döngüsü 0–23.
    static func yerel(_ kimlik: String) -> Locale {
        var c = Locale.Components(locale: Locale(identifier: kimlik))
        c.hourCycle = .zeroToTwentyThree
        return Locale(components: c)
    }

    /// Saat + dakika, 24 saatlik («21:34»).
    static func saat(_ kimlik: String) -> Date.FormatStyle {
        Date.FormatStyle.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits).locale(yerel(kimlik))
    }

    /// X401: saat + dakika + saniye, 24 saatlik («21:34:30») — yakınlaşan pencerede adım 1 dakikanın altındayken.
    static func saatSaniye(_ kimlik: String) -> Date.FormatStyle {
        Date.FormatStyle.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits).second(.twoDigits).locale(yerel(kimlik))
    }

    /// X401: gün + kısa ay + saat:dakika — saat adımı 1 günden uzun pencerede (aynı saat iki günde iki kez okunmasın).
    static func gunAySaat(_ kimlik: String) -> Date.FormatStyle {
        Date.FormatStyle.dateTime.day().month(.abbreviated).hour(.twoDigits(amPM: .omitted)).minute(.twoDigits).locale(yerel(kimlik))
    }

    /// Gün + kısa ay adı (TR «16 Kas» · EN «Nov 16»).
    static func gunAy(_ kimlik: String) -> Date.FormatStyle {
        Date.FormatStyle.dateTime.day().month(.abbreviated).locale(yerel(kimlik))
    }

    /// İnceleme notunun tarihi: gün + iki haneli ay + yıl (TR «16.11.2026» · EN «11/16/2026»).
    static func notTarihi(_ kimlik: String) -> Date.FormatStyle {
        Date.FormatStyle.dateTime.day().month(.twoDigits).year().locale(yerel(kimlik))
    }

    /// Kısa ay adı + yıl (TR «Kas 2026» · EN «Nov 2026»).
    static func ayYil(_ kimlik: String) -> Date.FormatStyle {
        Date.FormatStyle.dateTime.month(.abbreviated).year().locale(yerel(kimlik))
    }
}
