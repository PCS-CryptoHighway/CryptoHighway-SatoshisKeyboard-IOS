//
//  SK24SaatAraligi.swift
//  CryptoHighway · X259 (TF 2017 öncesi, 2026-11-14)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════════
//  Pro'da «24h Low $66,482.00» o anki canlı fiyat $65,952.01'den YÜKSEK yazıyordu
//  (`TF-2017-kanit/elle-deneme-yeni-aday/en/15-pro*.png`). Kaynaklar farklı:
//  24 saatlik en yüksek / en düşük CoinGecko'nun `/market/tickers` kaydından gelir
//  (sunucuda 30 sn önbellek, `MarketViewModel.loadTickerStats`, `start` başına bir
//  kez), canlı fiyat Binance tikinden (WS, saniyede birkaç). İki borsa, iki an.
//  Canlı fiyat son 24 saatin İÇİNDEDİR: aralık onu dışarıda bırakamaz.
//
//  ═══ KURAL ═══════════════════════════════════════════════════════════════════
//  Gösterilen en düşük = min(gelen en düşük, canlı) · en yüksek = max(gelen en yüksek, canlı).
//  Uydurma yok: her iki uç da ya CoinGecko'nun ya da canlı tikin GERÇEK sayısıdır
//  («her şey gerçek»). Veri yoksa (0) «—» kalır; canlı fiyat yoksa (≤ 0, NaN, ∞)
//  gelen sayılar aynen. Saf blok: Foundation dışında bağımlılık yok (swiftc probe).
//
//  Nöbet: tools/numbers/x259_24saat_guard.py (D davranış · R rol · K kaynak).
//

import Foundation

enum SK24SaatAraligi {
    struct Goruntu: Equatable {
        let dusuk: Double
        let yuksek: Double
    }

    /// `dusuk`/`yuksek` CoinGecko'nun 24 saatlik uçları (0 = veri yok), `canli` son tik.
    static func goster(dusuk: Double, yuksek: Double, canli: Double) -> Goruntu {
        guard canli.isFinite, canli > 0 else { return Goruntu(dusuk: dusuk, yuksek: yuksek) }
        let d = dusuk.isFinite && dusuk > 0 ? min(dusuk, canli) : dusuk
        let y = yuksek.isFinite && yuksek > 0 ? max(yuksek, canli) : yuksek
        return Goruntu(dusuk: d, yuksek: y)
    }
}
