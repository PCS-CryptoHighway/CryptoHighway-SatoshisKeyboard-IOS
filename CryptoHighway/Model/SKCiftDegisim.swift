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
