//
//  HaritaMetin.swift
//  CryptoHighway
//
//  ENVANTER HARİTASININ METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-10)
//
//  ═══ NİYE AYRI TABLO ══════════════════════════════════════════════════════
//  `Localizable.strings` bu turda başka bir hattın elinde (git: iki dil de
//  değişik durumda). Kardeş yüzey (`SicilMetin.swift`) aynı gün aynı dosyada
//  kapışıp bloğunu İZ BIRAKMADAN kaybetti. Kural değişmedi — gerçek `.strings`,
//  gerçek EN↔TR paritesi, nöbetle denetim — yalnız çakışma yüzeyi sıfırlandı:
//  bu yüzey `Harita.strings` taşır.
//
//  ═══ YEDEK BİR AYNADIR, İKİNCİ BİR GERÇEK DEĞİL ══════════════════════════
//  `enYedek` tablo bundle'a ulaşmazsa basılan hâldir: ekranda anahtar adı
//  değil DOĞRU İNGİLİZCE görünür. İki kopya ancak EŞİTLERSE ayna kalır —
//  `envanter_haritasi_guard.py` Y8 anahtar VE değer farkında kırmızı yanar.
//
//  ═══ KANAL METİNLERİ BURADA YOKTUR ═══════════════════════════════════════
//  Kanal adı ve mekanizma cümlesi ("Every Omegatsu you close rolls once…")
//  SUNUCUDAN gelir (`KanalSatiri.ad/satir/adTr/satirTr`). Boş hâl cümlesi de
//  öyle (`bosDurumMetni`). Bu tablo yalnız İSKELETİ taşır: başlık, sayaç,
//  "+N", boş durum, düşüş notu, VoiceOver ipuçları. İskelette oran, kademe,
//  geri sayım, "son şans" YOKTUR — nöbet Y4 metin metin sınar.
//
import Foundation

enum HaritaMetin {
    static let tablo = "Harita"
    /// Çoğul metin (`Harita.stringsdict`, E8 triyajı 2026-11-01): EN one/other, TR tek biçim.
    static func cogul(_ key: String, _ args: CVarArg...) -> String { AppLocale.cogul(tablo: tablo, key, args) }

    /// EN KANONİK GÖVDE — `en.lproj/Harita.strings` ile BİREBİR aynıdır (Y8).
    static let enYedek: [String: String] = [
        "harita.title": "THE MAP",
        "harita.subtitle": "Every piece names its road. Nothing here is hidden.",
        "harita.count.held": "%@ OF %@ HELD",
        "harita.count.unheld": "%@ ON THE MAP · %@",
        "harita.count.none": "%@ ON THE MAP · NONE HELD YET",
        "harita.card.unheld": "NOT HELD",
        "harita.less": "FEWER ROADS",
        "harita.a11y.more": "Shows every road for this piece",
        "harita.a11y.less": "Hides the extra roads",
        "harita.empty.title": "EVERY POSITION IS HELD",
        "harita.empty.body": "Nothing on the map is unheld. What remains is Quantum Reforge: levels, not pieces.",
        "harita.empty.cta": "OPEN QUANTUM REFORGE",
        "harita.failed.title": "THE MAP DID NOT LOAD · SHOWING THE CATALOG",
        "harita.failed.cta": "READ THE MAP AGAIN",
        "harita.a11y.opens.LFA": "Opens Laser Focus Again",
        "harita.a11y.opens.LEADERBOARD": "Opens the leaderboard",
        "harita.a11y.opens.TERMINAL": "Opens the Terminal caravan",
        "harita.a11y.opens.SUBSCRIPTION": "Opens subscriptions",
        "harita.a11y.opens.STORE": "Opens the Terminal caravan's cash shelf",
        "harita.a11y.opens.QUESTS": "Opens the daily quest",
        "harita.a11y.opens.SEASON": "Opens the Highway Pass",
        "harita.a11y.opens.EVENTS": "Opens live events",
        "harita.a11y.opens.YOK": "No destination. This road cannot be walked from here",
    ]

    /// Anahtarı UYGULAMA dilinde çözer — cihaz dili değil, oyuncunun SEÇTİĞİ dil.
    static func t(_ key: String) -> String {
        let yedek = enYedek[key] ?? key
        let cozulen = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: yedek, table: tablo)
        return cozulen.isEmpty ? yedek : cozulen
    }

    /// Biçimli metin (`%@`). Ayrı ad — `t` ile aynı adı taşısaydı iki
    /// argümanlı çağrı belirsiz olurdu.
    static func tf(_ key: String, _ args: CVarArg...) -> String {
        TurkceSayiEki.bicimle(t(key), args, dil: AppLocale.code)
    }
}

/// Yüzey dili — kanal metinlerinin EN/TR seçimi TEK yerden.
enum HaritaDil {
    static var tr: Bool { AppLocale.code.lowercased().hasPrefix("tr") }
}

/// Sayı biçimi — yüzey diline göre gruplanır (`Inventory.groupedCount` deseni).
enum HaritaBicim {
    static func sayi(_ n: Int) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.locale = LanguageManager.shared.locale
        return nf.string(from: NSNumber(value: n)) ?? "\(n)"
    }
}

/// Doktrin damgaları — EN kanonik, oyuncu metni DEĞİL. Dosyanın ve haritanın
/// dilidir; ekrana basılmaz, çevrilmez.
enum HaritaSozlugu {
    static let MANTRA = "EVERY PIECE NAMES ITS ROAD."
    static let MANTRA_YURUYUS = "THE ROAD IS NAMED. THE WALK IS YOURS."
}
