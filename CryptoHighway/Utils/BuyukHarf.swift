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
//  ⚠ Bu dosya BAĞIMSIZDIR (yalnız Foundation + SwiftUI): saf çekirdekleri
//    `swiftc` ile tek başına derleyen nöbetler (Tally · RecordHall · Fight
//    kapısı · Anteroom · SymbolFormatting) bu dosyayı yanlarına alır.
//    Uygulama dil kodunun TEK okuyucusu buradadır; `AppLocale.code` ve
//    `AppLocale.locale` buraya bakar.
//

import Foundation
import SwiftUI

/// Oyuncunun uygulama içinden seçtiği dil — anahtarın tek okuyucusu.
enum UygulamaDili {
    /// `LanguageManager` bu anahtarı ilk açılışta cihaz dilinden tohumlar.
    static var kod: String {
        UserDefaults.standard.string(forKey: "app_language") ?? "en"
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

extension StringProtocol {
    /// TEK büyük harf yardımcısı. `.dil` → uygulama dili · `.kod` → yerelsiz.
    func buyukHarf(_ kip: HarfKipi) -> String {
        uppercased(with: kip == .dil ? UygulamaDili.yerel : UygulamaDili.kodYereli)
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
