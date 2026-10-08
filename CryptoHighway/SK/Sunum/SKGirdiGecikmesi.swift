//
//  SKGirdiGecikmesi.swift
//  CryptoHighway · Satoshi's Keyboard · sunum paneli (M5 · I6-b)
//
//  DOKUNUŞTAN SONRAKİ KAREYE — p50 / p95
//  =====================================
//
//  Web emsalinin (`CryptoHighwayApp-w4/src/core/input-latency.ts`) portu:
//  aynı halka (240 örnek), aynı yüzdelik (sıralı dizide `⌊p/100 · n⌋`, sona
//  kırpılmış), aynı sıfır tabanı. Hedef de aynı: cevap BİR SONRAKİ karede
//  (120 Hz'te ~8,3 ms, 60 Hz'te ~16,7 ms).
//
//  ═══ iOS'TA NE ÖLÇÜLÜYOR ═════════════════════════════════════════════════
//  Örnek = `CADisplayLink.targetTimestamp − UITouch.timestamp`: dokunuşun
//  donanım zaman damgasından, cevabın ekrana çıkabileceği İLK karenin hedef
//  anına. İkisi aynı saatte (mach mutlak zamanı, `SKSistemZamani` başlığı).
//  Web'in `requestAnimationFrame` zamanı karenin BAŞIDIR; iOS'ta karşılığı
//  hedef andır — dokunuş ana iş parçacığı meşgulken geldiyse fark büyür ve
//  ölçülmek istenen şey tam budur. Kaydedici `SKSunumPenceresi.swift`te
//  (UIKit); bu dosya yalnız Foundation — nöbet onu fikstürle derler.
//
//  ⚠ YEREL: sayılar panelde gösterilir, hiçbir yere GÖNDERİLMEZ (web gibi).
//    KAPI-1'in ölçüsü `perf_sample` hattıdır; bu bir sunum aracı.
//

import Foundation

/// Dokunuş → sonraki kare gecikmesinin halkası (ms).
struct SKGirdiGecikmesi: Equatable {
    /// Web `MAX = 240`.
    static let kapasite = 240

    private(set) var ornekler: [Double] = []

    /// Negatif fark (saat dilimi kayması, eşzamanlı olay) sıfıra kırpılır.
    mutating func ekle(_ ms: Double) {
        guard ms.isFinite else { return }
        ornekler.append(max(0, ms))
        if ornekler.count > Self.kapasite { ornekler.removeFirst(ornekler.count - Self.kapasite) }
    }

    /// Web `percentile`: boşsa 0; sıralı dizide `min(n − 1, ⌊p/100 · n⌋)`.
    static func yuzdelik(_ degerler: [Double], _ p: Double) -> Double {
        guard !degerler.isEmpty else { return 0 }
        let sirali = degerler.sorted()
        let ix = min(sirali.count - 1, Int((p / 100 * Double(sirali.count)).rounded(.down)))
        return sirali[ix]
    }

    struct Ozet: Equatable {
        let sayi: Int
        let p50: Double
        let p95: Double
        let son: Double
    }

    var ozet: Ozet {
        Ozet(sayi: ornekler.count,
             p50: Self.yuzdelik(ornekler, 50),
             p95: Self.yuzdelik(ornekler, 95),
             son: ornekler.last ?? 0)
    }
}
