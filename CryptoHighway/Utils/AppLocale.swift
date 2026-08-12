//
//  AppLocale.swift
//  CryptoHighway
//
//  UYGULAMA DİLİ — TEK KAYNAK. `NSLocalizedString`in yerine geçer.
//
//  NEDEN VAR (2026-08-12, SE karne turunda GÖRÜLDÜ):
//  StreakHub'da tek kartta üç Türkçe cümlenin yanında iki İngilizce cümle
//  duruyordu — ve o iki cümlenin anahtarı İKİ TABLODA DA VARDI, Türkçesi
//  doğru yazılmıştı. Sebep çeviri eksiği değildi:
//
//    `NSLocalizedString` → `Bundle.main.localizedString(...)`
//    `Bundle.main` hangi .lproj'i okuyacağına UYGULAMA AÇILIRKEN, CİHAZIN
//    dil listesine bakarak karar verir ve bunu süreç ömrü boyunca önbelleğe
//    alır. Oyuncunun uygulama içinden seçtiği dili (`app_language`) HİÇ
//    görmez.
//
//  Yani cihazı İngilizce, uygulaması Türkçe olan her oyuncu — ve uygulama
//  içinde dil değiştiren HER oyuncu — karışık dilli paneller görüyordu.
//  `Text(LocalizedStringKey(...))` doğru çalışıyordu (o `.environment(\.locale)`
//  okur), `NSLocalizedString` çalışmıyordu; ikisi aynı ekranda yan yanaydı.
//
//  Karışık dilli tek panel, o yüzeyin bütün dürüstlük kredisini harcar
//  (13-esikler "üçüncü hata": metin çalışırken kendi hatalarıyla güveni
//  aşağı çekmek).
//
//  KURAL: yeni kodda `NSLocalizedString` KULLANILMAZ.
//    • View gövdesinde  → `Text(LocalizedStringKey("nokta.anahtar"))`
//    • String gereken yerde (alert başlığı, a11y, biçimli metin, ViewModel)
//      → `AppLocale.t("nokta.anahtar")` / `AppLocale.t("anahtar", arg)`
//
//  NOT: burada dil DEĞİŞTİRİLMEZ, yalnız OKUNUR. Değiştiren yer
//  `ChooseLanguageView` + `AppCoordinator`ın `.environment(\.locale)` /
//  `.id(currentLangCode)` zinciridir; o zincir görünümü yeniden kurunca bu
//  fonksiyon yeni dili döner (önbellek dil koduna göre anahtarlıdır).
//

import Foundation

enum AppLocale {

    /// Oyuncunun uygulama içinden seçtiği dil kodu. `LanguageManager` bu
    /// anahtarı ilk açılışta cihaz dilinden tohumlar.
    static var code: String {
        UserDefaults.standard.string(forKey: "app_language") ?? "en"
    }

    /// Dil koduna göre `.lproj` bundle'ı. Dil koduyla anahtarlı önbellek —
    /// dil değişince farklı girdi kullanılır, bayat kalmaz.
    /// Bundle bulunamazsa `.main`e düşer: en kötü hâlde bugünkü davranış.
    private static var cache: [String: Bundle] = [:]

    static func bundle(for code: String) -> Bundle {
        if let cached = cache[code] { return cached }
        // "tr-TR" gibi bölgeli kodlar için önek denemesi (tr-TR → tr).
        let candidates = [code, String(code.prefix(2))]
        for candidate in candidates {
            if let path = Bundle.main.path(forResource: candidate, ofType: "lproj"),
               let b = Bundle(path: path) {
                cache[code] = b
                return b
            }
        }
        cache[code] = .main
        return .main
    }

    /// Anahtarı UYGULAMA dilinde çözer. Karşılığı yoksa anahtarın kendisi
    /// döner (`NSLocalizedString`in davranışıyla aynı — sessiz boşluk yok).
    static func t(_ key: String) -> String {
        bundle(for: code).localizedString(forKey: key, value: nil, table: nil)
    }

    /// Biçimli metin — `%@`, `%d` vb. Aynı dil çözümü, sonra `String(format:)`.
    static func t(_ key: String, _ args: CVarArg...) -> String {
        String(format: bundle(for: code).localizedString(forKey: key, value: nil, table: nil),
               arguments: args)
    }

    /// PUSH İÇİN dil kodu — sunucunun şablon varyantı kümesine normalize.
    ///
    /// Sunucu varyantları `tr-TR` / `en-US` olarak tohumlanmıştır ve eşleşme
    /// birebirdir; bu yüzden istemci o kümeye çevirir. Uygulama dili
    /// KAYNAKTIR (cihaz dili değil) — oyuncu arayüzü hangi dilde okuyorsa
    /// bildirimi de o dilde alır.
    ///
    /// Bilinmeyen bir uygulama dili gelirse cihazın kendi kimliği döner:
    /// uydurma bir eşleme yapmaktansa sunucunun prefix eşlemesine bırakmak
    /// dürüsttür.
    static func pushLocale() -> String {
        switch code.lowercased().prefix(2) {
        case "tr": return "tr-TR"
        case "en": return "en-US"
        default:   return Locale.current.identifier.replacingOccurrences(of: "_", with: "-")
        }
    }

    /// `NSLocalizedString(_:value:comment:)` karşılığı — tabloda anahtar yoksa
    /// verilen varsayılan basılır.
    static func t(_ key: String, value: String) -> String {
        let resolved = bundle(for: code).localizedString(forKey: key, value: value, table: nil)
        return resolved.isEmpty ? value : resolved
    }
}
