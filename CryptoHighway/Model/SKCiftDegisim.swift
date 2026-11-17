//
//  SKCiftDegisim.swift
//  CryptoHighway
//
//  X371 — eşya çiftinin 24 sa değişimi BİLİNİYOR mu (Item Terminal çift listesi + Terminal kartı fiyat çipi).
//
//  Server `update24hStats` (`trade.pair.service.ts`) son 24 saatte işlem görmeyen çiftte `volume24h` VE
//  `priceChange24h`ı 0'a yazar; yeni doğan çift de `'0'` / `'0'` gelir. Bu durumda hacmin 0'ı BİLİNEN sıfırdır
//  (gerçekten işlem yok), değişimin 0'ı ise bir ölçüm değildir (ilk ve son işlem yok → değişim tanımsız).
//  Hacim > 0 iken değişim ilk ↔ son işlemden ölçülmüştür; tek işlemde 0 bilinen sıfırdır.
//  Kural (X346 · X351 · X352): bilinmeyen «—» soluk; bilinen sıfır sayıdır ama yön rengi almaz (X358 tur 13 § 5).
//

import Foundation

enum SKCiftDegisim {
    /// Gösterilecek 24 sa yüzdesi; `nil` = bilinmiyor (24 saatte işlem yok ya da sayı değil).
    static func bilinen(hacim: String, degisim: String) -> Double? {
        guard let h = Double(hacim), h.isFinite, h > 0,
              let d = Double(degisim), d.isFinite else { return nil }
        return d
    }

    /// Rengin yönü, GÖSTERİLEN (2 haneye yuvarlanmış) değerden: -1 · 0 · +1; bilinmiyorsa 0 (soluk).
    static func yon(_ degisim: Double?) -> Int {
        degisim.map { SKSayi.yuzdeYonu($0, hane: 2) } ?? 0
    }
}

/// X377 · Onay 292 Kalem 4 (HÜKÜM A′) — eşya çiftinin fiyatı kotasyon biriminin kapısından (`P1XSymbol.tutar`, KARAR 52 +
/// h.34): yumuşak para (P1X) → sanal $ (÷100, `$15,00`); eşya kotası → tam miktar + kotasyonun adı (`1.240,5 GOLD`).
/// Fiyat yok ya da sayı değil → «—» (ham sunucu metni `96000.5` basılmaz; `formattedPrice` P1X'i 100'e bölmez, NOT-11).
enum SKCiftFiyati {
    static func metin(_ lastPrice: String?, quoteAsset: String, quoteItemName: String?, dil: SKParaDili) -> String {
        guard let lastPrice, P1XSymbol.sayi(lastPrice) != nil else { return "—" }   // `ZeroLaw.unknownTight` baytı (dosya swiftc probunda bağımsız derlenir)
        let birim = P1XSymbol.isSoftCurrency(quoteAsset) ? quoteAsset : (quoteItemName ?? quoteAsset)
        return P1XSymbol.tutar(lastPrice, birim: birim, dil: dil)
    }
}
