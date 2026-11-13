//
//  CoinIconService.swift
//  CryptoHighway
//

import Foundation

/// Icons are used for in-game display purposes only (game asset visuals).
struct CoinIconService {
    /// X205 — sabit commit (upstream `master` 2026-11-13: 1a63530b, sürüm 0.18.1, 2022-08-22); `@master` içerik
    /// habersiz değişebilirdi. Lisans CC0-1.0 (atıf istemez); iz `tools/lisans/sabit/sabit.json › uzak` → `kayit.json`.
    /// Commit değişirse ikisi birlikte değişir (nöbet `x205_ikon_pin_guard`).
    private static let base = "https://cdn.jsdelivr.net/gh/spothq/cryptocurrency-icons@1a63530be6e374711a8554f31b17e4cb92c25fa5/32/color"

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
