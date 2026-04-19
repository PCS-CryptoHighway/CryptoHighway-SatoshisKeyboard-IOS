//
//  MarketModels.swift
//  CryptoHighway
//
//  Market data modelleri — backend proxy ile kullanılır
//

import Foundation

// MARK: - Candle (OHLC chart verisi)

struct Candle: Identifiable, Equatable {
    var id: Double { openTime }

    let openTime: Double
    let open: Double
    let high: Double
    let low: Double
    let close: Double
    let volume: Double
    let quoteVolume: Double
    let closeTime: Double
    let takerBuyQuoteVolume: Double

    var day: Date {
        Date(timeIntervalSince1970: openTime)
    }
}

// MARK: - Ticker24h (24 saatlik istatistikler)

struct Ticker24h: Identifiable {
    var id: String { symbol }

    let symbol: String
    let priceChange: String
    let priceChangePercent: String
    let lastPrice: String
    let highPrice: String
    let lowPrice: String
    let volume: String
    let quoteVolume: String
}

// MARK: - ExchangeInfo (desteklenen semboller)

enum ExchangeInfo {
    struct SymbolInfo: Identifiable {
        var id: String { symbol }

        let symbol: String
        let status: String
        let baseAsset: String
        let quoteAsset: String
    }
}
