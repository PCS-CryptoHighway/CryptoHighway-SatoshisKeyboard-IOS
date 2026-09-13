//
//  MarketIntervals.swift
//  CryptoHighway
//
//  🔴 ZİNCİR SINAMASI BULGUSU (Authenticity Katman 1, adım 4 — 2026-09-15)
//
//  Piyasa ekranı oyuncuya SUNUCUNUN BİLMEDİĞİ zaman aralıkları sunuyordu.
//  Ölçüm, iki deponun aynı gerçeği farklı söylediği yerde yapıldı:
//
//    SUNUCU  src/features/market/market.service.ts
//            TICK_INTERVALS        = ['1s', '1m', '1h']              (Redis tick)
//            KNOWN_LONG_INTERVALS  = ['1D','7D','1M','3M','1Y','ALL'] (CoinGecko)
//            ve bilinmeyen her aralık için:  `default: return 1`
//
//    iOS     MarketScreenViewModel.selectedIntervals
//            = ["1s","1m","3m","5m","30m","1h"]
//            IntervalsSheet.times
//            = ["1s","1m","3m","5m","30m","2h","6h","8h","12h","3d","1w","1M"]
//
//  ⇒ Oyuncu piyasa ekranında **"5m"** ya da **"30m"**e basıyordu; sunucu o
//    aralığı TANIMIYOR, sessizce **1 GÜNLÜK** grafiği dönüyordu. Grafik
//    yeniden çiziliyordu — yani ekran CEVAP VERMİŞ gibi görünüyor ama
//    düğmenin yazdığı şeyi göstermiyordu. Hata değil, SESSİZ YANLIŞ CEVAP.
//    (Sunucu bunu `market.getChart.unknown_interval` diye LOGLUYOR; oyuncu
//    tarafında hiçbir iz yok.)
//
//  ⚠ NİYE HİÇBİR NÖBET GÖRMEDİ: iki depo de KENDİ İÇİNDE tutarlıydı.
//    Bu kusuru yalnız ZİNCİR sınaması görebilirdi ve o adım bugün koştu.
//    Emsal: aynı aile, LFA düşüş oranlarının iki defteri (21.1x).
//
//  ⚠ NİYE `1Y` LİSTEDE YOK — ÖLÇÜLDÜ, keyfi değil:
//    `getCoinGeckoChart` gün sayısını 365'e KIRPIYOR (`Math.min(days, 365)`,
//    ücretsiz katman sınırı). `1Y` → 365 ve `ALL` → 1825 → 365. İkisi de
//    AYNI veriyi döner. İki ayrı düğme aynı sonucu veriyorsa biri yalandır;
//    `ALL` kalır (adı zaten "elimizdeki tüm geçmiş" demektir), `1Y` girmez.
//
//  BURASI TEK KAYNAKTIR. Ekrana çıkacak her aralık buradan gelir; elle
//  yazılmış aralık dizisi `pazar_araligi_aynasi_guard` tarafından reddedilir.
//

import Foundation

enum MarketIntervals {

    /// Sunucunun **tick** yolundan (Redis geçmişi) bildiği aralıklar.
    /// Ayna: `TICK_INTERVALS` · src/features/market/market.service.ts
    static let tick: [String] = ["1s", "1m", "1h"]

    /// Sunucunun **uzun** yolundan (CoinGecko) bildiği ve oyuncuya
    /// GÖSTERİLEBİLİR aralıklar. `1Y` bilerek dışarıda (yukarıdaki gerekçe).
    /// Ayna: `KNOWN_LONG_INTERVALS` eksi `1Y`.
    static let uzun: [String] = ["1D", "7D", "1M", "3M", "ALL"]

    /// Ekranda görünebilecek TEK küme — zaman sırasında.
    ///
    /// ⚠ `1m` (dakika) ile `1M` (ay) AYNI DEĞİL ve sunucu ayrımı BÜYÜK/küçük
    ///   harfle yapıyor; ikisi de listede ve ikisi de kasasıyla yazılır.
    static let bilinen: [String] = tick + uzun

    /// Piyasa ekranının açılıştaki seçimi — beşi de sunucunun bildiği.
    static let varsayilan: Set<String> = ["1s", "1m", "1h", "1D", "7D"]

    /// Bir aralık sunucunun bildiği bir aralık mı?
    static func bilinir(_ aralik: String) -> Bool { bilinen.contains(aralik) }
}
