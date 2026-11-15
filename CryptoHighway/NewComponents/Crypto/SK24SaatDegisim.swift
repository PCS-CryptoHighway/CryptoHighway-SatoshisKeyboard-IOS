//
//  SK24SaatDegisim.swift
//  CryptoHighway · X306 (TF 2017 öncesi, 2026-11-15)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════════
//  Pro başlığında fiyat canlı akarken 24 saatlik değişim SABİT kalıyordu: üç karede üç farklı fiyat,
//  aynı tutar −$1.118,67 (`TF-2017-kanit/son-dogrulama-9497a97e/tr/50…`, `52…`, `59…`). Kaynak: tutar ve
//  yüzde CoinGecko `/market/tickers` kaydından (`MarketViewModel.loadTickerStats`, `start` başına bir
//  kez) yazılıyor, fiyat ise Binance tikinden saniyede birkaç kez. 1.3'te de aynı (ch-repos, aynı kod).
//
//  ═══ KURAL ═══════════════════════════════════════════════════════════════════
//  CoinGecko tanımı: `price_change_24h = current_price − 24 saat önceki fiyat`. O referans aynı kayıttan
//  türetilir (`referans = anlık − değişim`), gösterilen değişim = canlı − referans, yüzde = değişim / referans.
//  Uydurma yok: referans gelen kaydın kendi iki sayısıdır, canlı fiyat ekrandaki tiktir. Referans
//  kurulamıyorsa (değişim yok, anlık ≤ 0, referans ≤ 0, NaN, ∞) ya da canlı fiyat yoksa gelen sayılar aynen.
//  Saf blok: Foundation dışında bağımlılık yok (swiftc probe).
//
//  Nöbet: tools/numbers/x306_24saat_degisim_guard.py (D davranış · R rol · K kaynak).
//

import Foundation

enum SK24SaatDegisim {
    struct Goruntu: Equatable {
        let degisim: Double
        let yuzde: Double
    }

    /// 24 saat önceki fiyat: gelen kaydın `anlik` fiyatı eksi `degisim`i. Kurulamıyorsa `nil`.
    static func referans(anlik: Double, degisim: Double?) -> Double? {
        guard let degisim, degisim.isFinite, anlik.isFinite, anlik > 0 else { return nil }
        let r = anlik - degisim
        return r.isFinite && r > 0 ? r : nil
    }

    /// Gösterilen değişim: referans + canlı fiyat varsa canlıdan türetilir, yoksa gelen sayılar aynen.
    static func goster(referans: Double?, canli: Double, gelenDegisim: Double, gelenYuzde: Double) -> Goruntu {
        guard let referans, referans.isFinite, referans > 0, canli.isFinite, canli > 0 else {
            return Goruntu(degisim: gelenDegisim, yuzde: gelenYuzde)
        }
        let d = canli - referans
        return Goruntu(degisim: d, yuzde: d / referans * 100)
    }
}
