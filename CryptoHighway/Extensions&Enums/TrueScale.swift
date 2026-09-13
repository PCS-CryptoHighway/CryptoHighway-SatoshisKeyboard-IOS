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
    static func exact(_ v: Int) -> String {
        ledgerFormatter.string(from: NSNumber(value: v)) ?? "\(v)"
    }

    // MARK: - FACT — PARA (PnL / bakiye / değer)

    /// Para değeri, daima 2 hane, kısaltmasız. FACT-1/2/3.
    static func exactMoney(_ v: Double) -> String {
        guard v.isFinite else { return "0.00" }
        return moneyFormatter.string(from: NSNumber(value: v)) ?? String(format: "%.2f", v)
    }

    /// `Decimal` değer → "12.34". **DOUBLE'A UĞRAMAZ.**
    ///
    /// 🔴 NİYE VAR (2026-09-13, `karne/probe/wallet.png`): cüzdanın havuz
    ///    şeritleri `Double` üzerinden hesaplanıyordu. `Double`ın çözünürlüğü
    ///    4,5 katrilyonun üstünde 0,5'e çıkar; 4.067.990.958.340.273'ün
    ///    %90'ı gerçekte ...245,70 iken ekranda ...246,00 çıkıyordu. Parçalar
    ///    bütünü 0,30 AŞIYORDU ve hata OYUNCUNUN LEHİNEYDİ — yasa bunu ayrıca
    ///    yasaklar ("hiçbir yuvarlama oyuncunun lehine olamaz").
    static func exactMoney(_ d: Decimal) -> String {
        moneyFormatter.string(from: NSDecimalNumber(decimal: d))
            ?? NSDecimalNumber(decimal: d).stringValue
    }

    /// Backend Decimal string'i (örn. "12.340000000000002") → "12.34".
    /// Ham `String(num)` sızıntısına karşı tek savunma hattı.
    static func exactMoney(_ s: String?) -> String {
        guard
            let raw = s?.trimmingCharacters(in: .whitespacesAndNewlines),
            !raw.isEmpty,
            let dec = Decimal(string: raw, locale: Locale(identifier: "en_US_POSIX"))
        else { return "0.00" }
        return moneyFormatter.string(from: NSDecimalNumber(decimal: dec))
            ?? String(format: "%.2f", (dec as NSDecimalNumber).doubleValue)
    }

    // MARK: - FACT — MİKTAR (ödül / maliyet / item fiyatı)

    /// Bakiyeye yazılacak ödül veya ödenecek maliyet. FACT-4 / FACT-6.
    static func exactAmount(_ v: Double) -> String {
        guard v.isFinite else { return "0" }
        return amountFormatter.string(from: NSNumber(value: v)) ?? "\(Int(v))"
    }

    /// Backend Decimal string'i → gruplu tam miktar. Parse edilemezse ham
    /// string aynen döner (uydurma sayı basmaktan iyidir).
    static func exactAmount(_ s: String?) -> String {
        guard
            let raw = s?.trimmingCharacters(in: .whitespacesAndNewlines),
            !raw.isEmpty
        else { return "0" }
        guard let dec = Decimal(string: raw, locale: Locale(identifier: "en_US_POSIX"))
        else { return raw }
        return amountFormatter.string(from: NSDecimalNumber(decimal: dec)) ?? raw
    }
}
