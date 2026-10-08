//
//  TrueScale.swift
//  CryptoHighway
//
//  SAYI POLİTİKASI — tek geçit (Doctrine/TME_STREAK_DESIGN_V4.md §7b.6).
//
//  YASA (§7b.1):
//    (1) Biten sayılır, süren sayılmaz.
//    (2) Oyuncunun YANLIŞ BİLMEKTEN ZARAR GÖRECEĞİ her sayı daima tam ve
//        doğrudur — ve (2) daima (1)'i EZER.
//
//  LEDGER LINE (§7b.2): bakiye · fiyat/kotasyon · PnL/margin/size/entry/liq ·
//  maliyet/fiyat etiketi · kullanıcı girdisi · bakiyeye yazılan ödül miktarı ·
//  dışa aktarılan kayıt · güvenlik · uyarı · borç → hepsi FACT'tir; ASLA
//  ölçeklenmez, ASLA gizlenmez, ASLA kısaltılmaz.
//
//  YUVARLAMA (§7b.5): "hiçbir yuvarlama oyuncunun LEHİNE olamaz."
//  Bu yüzden buradaki her formatter `.floor` (−∞ yönüne) yuvarlar — işaretli
//  değer üzerinde. Kâr eksik, ZARAR TAM (asla küçük) görünür. Kanonik
//  `formatToShortNumber` (SymbolFormatting.swift) zaten aynı davranışta;
//  yerel `String(format: "%.1fK")` kopyaları HALF-UP oldukları için yasaktır.
//
//  DİL (K6 · I-K6-8, KARAR 52 b/i): her formatter `dil: SKParaDili` alır —
//  uygulamanın SEÇİLİ dili (`AppLocale.paraDili`), cihaz bölgesi değil.
//  EN `12,340.50` · TR `12.340,50`. Rakamlar ve `.floor` yuvarlama İKİ DİLDE
//  AYNIDIR: tek `en_US_POSIX` formatter rakamı kurar, `yerel` yalnız ayracı
//  dile çevirir (EN çıktısı bayt bayt eskisi). Dilsiz imzalar geçişte
//  deprecated, eski çıktıyla kalır (çağrı yeri I-K6-5/7/9); I-K6-son siler.
//
//  NOT: burada yalnız BUGÜN ÇAĞRILAN fonksiyonlar vardır. FACT-BALANCE
//  `balance()` formu (`1.9M+`) bilinçli olarak YAZILMADI — v1 varsayılanı
//  "daima tam" (denetim kararı R5 / BLOKE-7).
//

import Foundation

enum TrueScale {

    // MARK: - Formatters (statik — sıcak yolda alloc yok, 120Hz bütçesi)

    /// Tam sayı, gruplu. "1234" → "1,234"
    private static let ledgerFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.locale = Locale(identifier: "en_US_POSIX")
        nf.numberStyle = .decimal
        nf.usesGroupingSeparator = true
        nf.minimumFractionDigits = 0
        nf.maximumFractionDigits = 0
        nf.roundingMode = .floor
        return nf
    }()

    /// Para: daima 2 hane, gruplu. "12340.500000001" → "12,340.50"
    private static let moneyFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.locale = Locale(identifier: "en_US_POSIX")
        nf.numberStyle = .decimal
        nf.usesGroupingSeparator = true
        nf.minimumFractionDigits = 2
        nf.maximumFractionDigits = 2
        nf.roundingMode = .floor
        return nf
    }()

    /// Miktar (P1X / Gold / item fiyatı): tam sayıysa kesir yok, değilse ≤2 hane.
    /// "5200" → "5,200" · "1240.5" → "1,240.5"
    private static let amountFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.locale = Locale(identifier: "en_US_POSIX")
        nf.numberStyle = .decimal
        nf.usesGroupingSeparator = true
        nf.minimumFractionDigits = 0
        nf.maximumFractionDigits = 2
        nf.roundingMode = .floor
        return nf
    }()

    // MARK: - R2 LEDGER — tam sayı

    /// Gruplu tam sayı. Bakiyeye yazılan Gold, üye sayısı, anchor değeri…
    /// EN `1,234` · TR `1.234`.
    static func exact(_ v: Int, dil: SKParaDili) -> String {
        yerel(ledgerFormatter.string(from: NSNumber(value: v)) ?? "\(v)", dil)
    }

    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-5/7/9)")
    static func exact(_ v: Int) -> String { exact(v, dil: .en) }

    // MARK: - FACT — PARA (PnL / bakiye / değer)

    /// Para değeri, daima 2 hane, kısaltmasız. FACT-1/2/3.
    /// EN `12,340.50` · TR `12.340,50`.
    static func exactMoney(_ v: Double, dil: SKParaDili) -> String {
        guard v.isFinite else { return yerel("0.00", dil) }
        return yerel(moneyFormatter.string(from: NSNumber(value: v)) ?? String(format: "%.2f", v), dil)
    }

    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-5/7/9)")
    static func exactMoney(_ v: Double) -> String { exactMoney(v, dil: .en) }

    /// `Decimal` değer → "12.34". **DOUBLE'A UĞRAMAZ.**
    ///
    /// 🔴 NİYE VAR (2026-09-13, `karne/probe/wallet.png`): cüzdanın havuz
    ///    şeritleri `Double` üzerinden hesaplanıyordu. `Double`ın çözünürlüğü
    ///    4,5 katrilyonun üstünde 0,5'e çıkar; 4.067.990.958.340.273'ün
    ///    %90'ı gerçekte ...245,70 iken ekranda ...246,00 çıkıyordu. Parçalar
    ///    bütünü 0,30 AŞIYORDU ve hata OYUNCUNUN LEHİNEYDİ — yasa bunu ayrıca
    ///    yasaklar ("hiçbir yuvarlama oyuncunun lehine olamaz").
    static func exactMoney(_ d: Decimal, dil: SKParaDili) -> String {
        yerel(moneyFormatter.string(from: NSDecimalNumber(decimal: d))
                  ?? NSDecimalNumber(decimal: d).stringValue, dil)
    }

    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-5/7/9)")
    static func exactMoney(_ d: Decimal) -> String { exactMoney(d, dil: .en) }

    /// Backend Decimal string'i (örn. "12.340000000000002") → "12.34".
    /// Ham `String(num)` sızıntısına karşı tek savunma hattı.
    static func exactMoney(_ s: String?, dil: SKParaDili) -> String {
        guard
            let raw = s?.trimmingCharacters(in: .whitespacesAndNewlines),
            !raw.isEmpty,
            let dec = Decimal(string: raw, locale: Locale(identifier: "en_US_POSIX"))
        else { return yerel("0.00", dil) }
        return yerel(moneyFormatter.string(from: NSDecimalNumber(decimal: dec))
                         ?? String(format: "%.2f", (dec as NSDecimalNumber).doubleValue), dil)
    }

    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-5/7/9)")
    static func exactMoney(_ s: String?) -> String { exactMoney(s, dil: .en) }

    // MARK: - FACT — MİKTAR (ödül / maliyet / item fiyatı)

    /// Bakiyeye yazılacak ödül veya ödenecek maliyet. FACT-4 / FACT-6.
    /// EN `1,240.5` · TR `1.240,5`.
    static func exactAmount(_ v: Double, dil: SKParaDili) -> String {
        guard v.isFinite else { return "0" }
        return yerel(amountFormatter.string(from: NSNumber(value: v)) ?? "\(Int(v))", dil)
    }

    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-5/7/9)")
    static func exactAmount(_ v: Double) -> String { exactAmount(v, dil: .en) }

    /// Backend Decimal string'i → gruplu tam miktar. Parse edilemezse ham
    /// string aynen döner (uydurma sayı basmaktan iyidir).
    static func exactAmount(_ s: String?, dil: SKParaDili) -> String {
        guard
            let raw = s?.trimmingCharacters(in: .whitespacesAndNewlines),
            !raw.isEmpty
        else { return "0" }
        guard let dec = Decimal(string: raw, locale: Locale(identifier: "en_US_POSIX"))
        else { return raw }
        return amountFormatter.string(from: NSDecimalNumber(decimal: dec)).map { yerel($0, dil) } ?? raw
    }

    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-5/7/9)")
    static func exactAmount(_ s: String?) -> String { exactAmount(s, dil: .en) }

    // MARK: - DİL

    /// `en_US_POSIX` çıktısının (`12,340.50`: rakam · `,` · `.` · `-`) ayracını
    /// dile çevirir: EN aynen · TR `12.340,50`. Rakam ve yuvarlama dokunulmaz.
    static func yerel(_ posix: String, _ dil: SKParaDili) -> String {
        guard dil == .tr else { return posix }
        return String(posix.map { $0 == "," ? "." : ($0 == "." ? "," : $0) })
    }
}
