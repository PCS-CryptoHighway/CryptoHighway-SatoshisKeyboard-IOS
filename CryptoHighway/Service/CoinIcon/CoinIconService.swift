//
//  CoinIconService.swift
//  CryptoHighway
//

import Foundation

/// Icons are used for in-game display purposes only (game asset visuals).
struct CoinIconService {
    private static let base = "https://cdn.jsdelivr.net/gh/spothq/cryptocurrency-icons@master/32/color"

    /// "BTCUSDT", "BTC", "btc" gibi her formattan URL üretir
    static func url(for symbol: String) -> URL? {
        let base = symbol
            .buyukHarf(.kod)
            .replacingOccurrences(of: "USDT", with: "")
            .replacingOccurrences(of: "BUSD", with: "")
            .lowercased()
        return URL(string: "\(Self.base)/\(base).png")
    }
}
