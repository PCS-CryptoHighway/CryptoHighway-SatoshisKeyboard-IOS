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
//  ═══ K163 (c)+(d) · REFERANS FİYATIN KAYNAĞINDAN (DERSLER KARAR 163, 2026-11-16) ═══════════════════════════
//  Canlı fiyat Binance'ten gelir; referans da oradan ve kayan pencereyle gelir: Server `/market/tickers` EKLEME alanları
//  `open24h` (Binance `ticker/24hr` `openPrice`) + `open24hAt` (pencerenin başı, ms) — ikisi birlikte var ya da yok.
//  Varsa referans = `open24h` (her okumada tazelenir → pencere kayar); Piyasa listesi de yüzdeyi aynı formülle
//  (`yuzde`, canlı ÷ open24h − 1) türetir → Pro başlığıyla AYNI sayı. Yoksa (Binance'te olmayan coin, eski Server,
//  Binance hatası) bugünkü hâl aynen: CoinGecko türetmesi (X306) ve listede CoinGecko yüzdesi.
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

    /// K163 (c): Binance 24 sa açılışı — `open24h` + `open24hAt` ikisi birlikte ve geçerliyse açılış, değilse `nil`.
    static func binanceAcilis(_ acilis: Double?, _ acilisAn: Double?) -> Double? {
        guard let acilis, let acilisAn, acilis.isFinite, acilis > 0, acilisAn.isFinite, acilisAn > 0 else { return nil }
        return acilis
    }

    /// K163 (c)+(d): 24 sa referansı — Binance açılışı varsa o, yoksa CoinGecko kaydından (X306, bugünkü hâl).
    static func referans(acilis: Double?, acilisAn: Double?, anlik: Double, degisim: Double?) -> Double? {
        binanceAcilis(acilis, acilisAn) ?? referans(anlik: anlik, degisim: degisim)
    }

    /// K163 (c): liste yüzdesi — `goster` ile AYNI formül (Pro başlığıyla aynı sayı); referans ya da canlı yoksa gelen aynen.
    static func yuzde(referans: Double?, canli: Double, gelenYuzde: Double) -> Double {
        goster(referans: referans, canli: canli, gelenDegisim: 0, gelenYuzde: gelenYuzde).yuzde
    }

    /// X346 (KARAR 163 c+d): gösterilen yüzde GERÇEK mi — referans + canlı fiyattan türüyorsa (`goster`ın türetme kapısı)
    /// ya da sunucu yüzdeyi verdiyse evet; ikisi de yoksa ekrandaki `0` «bilinmiyor»dur → başlık «—», renksiz.
    static func bilinen(referans: Double?, canli: Double, gelenYuzdeVar: Bool) -> Bool {
        if let referans, referans.isFinite, referans > 0, canli.isFinite, canli > 0 { return true }
        return gelenYuzdeVar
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
