//
//  CanliOncelik.swift
//  CryptoHighway · canlı fiyatın önceliği (X157)
//
//  «Yanıt yerel yeniyi ezer»: REST fiyatı canlı WS fiyatından eskidir —
//  `/market/tickers` CoinGecko'dan gelir ve sunucuda 30 sn önbellekte yaşar,
//  grafiğin son noktası da isteğin çıktığı anındır. Yoklama (`PriceTickService`,
//  5 sn) ve Pro'nun `start`/24 sa okuması bu fiyatı ortak depoya ve
//  `lastPrice`'a yazınca WS'nin taze fiyatı geri sıçrıyordu (X157 simi: WS
//  ≤ 1 sn önceyken depo + Pro 5 sn'de bir $69,104.00'a döndü, sapma $47'ye dek).
//  Kural: sembolün son WS tiki TAZE iken (terminalin eşiği, Server `TAZE_MS`)
//  yanıt fiyatı yazmaz; WS sessizse yanıt yine yedek olarak yazar.
//
//  Yalnız Foundation (`x157_canli_oncelik_guard` swiftc'de derler).
//

import Foundation

enum CanliOncelik {
    /// Yanıt fiyatı yazabilir mi: sembolde hiç WS tiki yoksa ya da son tik bayatsa.
    static func yanitYazar(sonCanliAn: TimeInterval?, simdi: TimeInterval) -> Bool {
        guard let an = sonCanliAn else { return true }
        return SKTerminalTazelik.bayat(yasMs: Int(((simdi - an) * 1000).rounded()))
    }

    /// X159: yanıt değeri ile son canlı değer arasında seçim — canlı değer taze iken o kalır, yoksa yanıt.
    /// (`PositionsViewModel.setPositions`: 30 sn önbellekli `/positions` yanıtı canlı pozisyon PnL'ini ezmez.)
    static func secim<T>(yanit: T, canli: T?, canliAn: TimeInterval?, simdi: TimeInterval) -> T {
        guard let canli, !yanitYazar(sonCanliAn: canliAn, simdi: simdi) else { return yanit }
        return canli
    }
}
