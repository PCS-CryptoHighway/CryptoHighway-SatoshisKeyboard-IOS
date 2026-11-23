//
//  BuyukHarf.swift
//  CryptoHighway
//
//  BÜYÜK HARF — TEK YARDIMCI (sk-dil-tarama, 2026-09-30)
//
//  Bulgu (efsane karesi): EN dilde "TRİAL · CAN'T BE REFORGED", "VİRTUAL $".
//  `.textCase(.uppercase)` ortamın `locale`ini okur; ortama uygulama dili
//  konmamış bir kökte (probe, ayrı `UIHostingController`) CİHAZIN yereli
//  kalır ve Türkiye bölgeli cihazda İngilizce metin noktalı İ alır. Tersi de
//  aynı sınıftır: `String.uppercased()` yerelsizdir, Türkçe "seviye" →
//  "SEVIYE" (noktasız) çıkar.
//
//  KURAL: büyük harf ya UYGULAMA DİLİYLE (`.dil`: oyuncunun okuduğu
//  çevrilmiş metin) ya YERELSİZ (`.kod`: sembol, sunucu kodu, sunucudan
//  gelen İngilizce ad, sözlük anahtarı) yapılır; kip her çağrıda YAZILIR.
//  Çıplak `.uppercased()` · `localizedUppercase` · `.textCase(.uppercase)`
//  kodda geçmez — `tools/numbers/buyuk_harf_yereli_guard.py` ölçer.
//
//  KELİME DÜZEYİ (iOS Blok 323 · KARAR 110 (e) eki, 2026-10-16): karışık
//  Türkçe cümlede İngilizce KALAN söz (eşya/özellik adı: Fire, Omegatsu,
//  Reforge, Boost Scroll, Master…) `.dil` kipinde de YERELSİZ büyür, Türkçe
//  sözler Türkçe kuralla: «🔥 Fire yığını» → «🔥 FIRE YIĞINI» (FİRE değil),
//  «Kadim Terminal» → «KADİM TERMİNAL». Söz listesi TEK KAYNAK:
//  `IngilizceSozler` (aşağıda) — `katalog` Server katalog adlarının sözleri,
//  `karar` KARAR'lı İngilizce kalanlar; `tools/i18n/ingilizce_soz_323_guard.py`
//  listeyi Server seed'iyle eşitler, RN `src/sk/harf` bayt bayt aynısını taşır.
//  ⚠ `.textCase(.uppercase)` yolu (`rdlYazi` rol kasası, `appBuyukHarf`)
//    metne erişmez; o yolda İngilizce söz tabloda BÜYÜK saklanır
//    (`tr_buyuk_ad_guard`).
//
//  ⚠ Bu dosya BAĞIMSIZDIR (yalnız Foundation + SwiftUI): saf çekirdekleri
//    `swiftc` ile tek başına derleyen nöbetler (Tally · RecordHall · Fight
//    kapısı · Anteroom · SymbolFormatting) bu dosyayı yanlarına alır.
//    Uygulama dil kodunun TEK okuyucusu buradadır; `AppLocale.code` ve
//    `AppLocale.locale` buraya bakar.
//

import Foundation
import SwiftUI

/// Oyuncunun uygulama içinden seçtiği dil — anahtarın tek okuyucusu.
///
/// BELLEKTE ÖNBELLEK (#478, 2026-11-23): `kod` her `AppLocale.t` /
/// `buyukHarf(.dil)` çağrısında okunur; her okumada `UserDefaults` sorgusu
/// SK Terminal'de (Debug, sim) ana iş parçacığının %43'ünü yiyordu ve iki
/// hang'in 117 ms'sinin 80'i buradaydı (IOS-xcode `donusum-kanit/perf/OLCUM.md`).
/// Değer bellekte tutulur ve YAZAN HER YOLDA bayatlar:
///   · süreç içi her `UserDefaults` yazımı (`@AppStorage("app_language")`
///     görünümleri, `LanguageManager`, `removeObject`, başka örnek) →
///     `UserDefaults.didChangeNotification` (yazanın iş parçacığında,
///     EŞZAMANLI — yazma döndüğünde önbellek zaten bayattır);
///   · süreç dışı yazım (cfprefsd) → anahtara KVO (`Gozcu`).
/// Okuma ile bayatlama yarışı nesil sayacıyla kapanır: okunan değer, okuma
/// sürerken bir yazım geldiyse önbelleğe YAZILMAZ.
enum UygulamaDili {
    private static let anahtar = "app_language"
    private static let kilit = NSLock()
    private static var bellek: String?
    private static var nesil: UInt64 = 0

    /// Anahtarın KVO gözcüsü — süreç dışı yazımı da yakalar.
    private final class Gozcu: NSObject {
        override init() {
            super.init()
            UserDefaults.standard.addObserver(self, forKeyPath: UygulamaDili.anahtar, options: [], context: nil)
        }
        override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                                   change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
            UygulamaDili.bayatla()
        }
    }

    /// Gözcüler ilk okumada BİR KEZ kurulur (önbellek gözcüsüz dolmaz).
    private static let gozculer: (NSObjectProtocol, Gozcu) = (
        NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification,
                                               object: nil, queue: nil) { _ in bayatla() },
        Gozcu()
    )

    /// Önbelleği düşürür; sıradaki `kod` okuması `UserDefaults`tan tazeler.
    static func bayatla() {
        kilit.lock()
        nesil &+= 1
        bellek = nil
        kilit.unlock()
    }

    /// `LanguageManager` bu anahtarı ilk açılışta cihaz dilinden tohumlar.
    static var kod: String {
        _ = gozculer
        kilit.lock()
        if let k = bellek {
            kilit.unlock()
            return k
        }
        let okunan = nesil
        kilit.unlock()
        // Kilit dışında okunur: yazım bildirimi kilidi beklerken UserDefaults
        // kendi kilidini tutuyor olabilir (kilitlenme sırası tersine dönmez).
        let k = UserDefaults.standard.string(forKey: "app_language") ?? "en"
        kilit.lock()
        if nesil == okunan { bellek = k }
        kilit.unlock()
        return k
    }

    /// Uygulama dilinin yereli — dil koduyla önbellekli (`rdlYazi` her
    /// gövdede okur; dil değişince yeni girdi kurulur, bayat kalmaz).
    private static var onbellek: (kod: String, yerel: Locale)?
    static var yerel: Locale {
        let c = kod
        if let o = onbellek, o.kod == c { return o.yerel }
        let y = Locale(identifier: c)
        onbellek = (c, y)
        return y
    }

    /// Yerelsiz büyük harf — kodlar ve İngilizce veri için (i → I, İ üretmez).
    static let kodYereli = Locale(identifier: "en_US_POSIX")
}

/// Büyük harfin hangi yerelle yapılacağı — her çağrıda açık yazılır.
enum HarfKipi {
    /// Oyuncunun okuduğu çevrilmiş metin: UYGULAMA dili (TR'de i → İ).
    case dil
    /// Sembol, sunucu kodu, sunucudan gelen İngilizce ad, sözlük anahtarı.
    case kod
}

/// İNGİLİZCE KALAN SÖZLER — TEK KAYNAK (KARAR 110 (e) eki · iOS Blok 323).
///
/// Karışık Türkçe cümlede bu sözler `.dil` kipinde YERELSİZ büyür (i → I).
/// Biçim RN ile bayt bayt aynıdır: her dizi kod noktası sırasında, tekrarsız,
/// söz başına bir literal. Yeni söz yalnız Server kataloğuna giren eşya adıyla
/// (`katalog`, nöbet Server'la eşitler) ya da bir KARAR'la (`karar`) girer.
enum IngilizceSozler {
    /// Server katalog adlarının sözleri (DB `Item.name`, KARAR 105): kanonik
    /// seed hattı item.seed.json · start.ts · sk-items.seed.ts · coin-esyalari.
    static let katalog: [String] = [
        "APS", "Attack", "Bender", "Bitcoin", "Blade", "Boost", "Bug", "Chaos", "Circuit", "Coin",
        "Copy", "Cosmetic", "Critical", "Dawn", "Demolition", "Enforcer", "Eraser", "Ethereum", "Fetcher", "Fire",
        "Gauntlet", "Gold", "H2O", "Jammer", "Jupiter", "Keyboard", "Knife", "Lens", "Lifter", "Master",
        "Momentum", "Omegatsu", "Overdrive", "PAX", "Prism", "Quantum", "Ram", "Refine", "Reforge", "Refractor",
        "Satoshi", "Scroll", "Signal", "Simian", "Skewer", "Solana", "Spear", "Spiker", "Sweeper", "Ultimate",
        "of",
    ]

    /// Katalogda olmayan İngilizce kalanlar: KARAR 57 (c) Vested/Vesting ·
    /// 59 (l) Founder · 60 Daily Streak · 23 (b) Fun/Ranked · 105 (a) Mugetsu ·
    /// 110 (c) PnL · 110 (e) basamak adları Standard/Paragon/Ancient/Primal ·
    /// Blok 327: KARAR 57 "İngilizce kalanlar" listesinin bütün sözleri
    /// (First Strike · trailing stop · anti-sniper · Laser Focus Again ·
    /// PUMPING/DUMPING · VIRTUAL $ · SK·AI …; dayanak nöbetin `KARAR_SOZLERI`).
    static let karar: [String] = [
        "AI", "Again", "Ancient", "Arcade", "Arena", "BTC", "Bonding", "DEV", "DUMPING", "Daily",
        "ELO", "ETH", "Fall", "First", "Focus", "Founder", "Fun", "JUP", "KEYS", "LFA",
        "LFK", "LOCK", "LONG", "LUCKY", "Laser", "Legendary", "Merge", "Mugetsu", "ON", "PUMPING",
        "Paragon", "PnL", "Primal", "PvP", "Ranked", "SHORT", "SK", "SOL", "Standard", "Streak",
        "Strike", "VIRTUAL", "Vested", "Vesting", "anti", "curve", "loss", "mark", "nonce", "profit",
        "pump", "royale", "rug", "sniper", "stop", "take", "token", "trailing",
    ]

    /// Yerelsiz küçük harfli arama kümesi.
    static let kume: Set<String> = Set((katalog + karar).map { $0.lowercased(with: UygulamaDili.kodYereli) })

    /// Söz listede mi? Tam söz ya da İngilizce çoğulu (söz + s: «Coins»).
    static func iceriyor(_ soz: String) -> Bool {
        let k = soz.lowercased(with: UygulamaDili.kodYereli)
        if kume.contains(k) { return true }
        return k.count > 2 && k.hasSuffix("s") && kume.contains(String(k.dropLast()))
    }

    /// Kelime düzeyinde büyük harf: söz = harf/rakam dizisi; listedeki söz
    /// yerelsiz, öteki her parça `yerel` ile büyür («Refine Master'ın» →
    /// «REFINE MASTER'IN»: ek kesmeden sonra ayrı söz, Türkçe kuralla).
    static func buyut(_ s: String, yerel: Locale) -> String {
        var cikti = ""
        var parca = ""
        var sozMu = false
        func bosalt() {
            guard !parca.isEmpty else { return }
            let y = sozMu && iceriyor(parca) ? UygulamaDili.kodYereli : yerel
            cikti += parca.uppercased(with: y)
            parca = ""
        }
        for ch in s {
            let harf = ch.isLetter || ch.isNumber
            if harf != sozMu {
                bosalt()
                sozMu = harf
            }
            parca.append(ch)
        }
        bosalt()
        return cikti
    }
}

extension StringProtocol {
    /// TEK büyük harf yardımcısı. `.dil` → uygulama dili, İngilizce kalan söz
    /// kelime düzeyinde yerelsiz (`IngilizceSozler`) · `.kod` → yerelsiz.
    func buyukHarf(_ kip: HarfKipi) -> String {
        let yerel = kip == .dil ? UygulamaDili.yerel : UygulamaDili.kodYereli
        return kip == .dil ? IngilizceSozler.buyut(String(self), yerel: yerel) : uppercased(with: yerel)
    }
}

extension Character {
    func buyukHarf(_ kip: HarfKipi) -> String { String(self).buyukHarf(kip) }
}

extension View {
    /// `.textCase` + UYGULAMA dilinin yereli, tek yerde. Ortamın yereli
    /// kökte kurulmamış olsa da (probe, ayrı hosting) harf dönüşümü oyuncunun
    /// seçtiği dille yapılır.
    func appBuyukHarf(_ kasa: Text.Case? = .uppercase) -> some View {
        self
            .textCase(kasa)
            .environment(\.locale, UygulamaDili.yerel)
    }
}
