//
//  MarketService.swift
//  CryptoHighway
//
//  Market data proxy — tüm fiyat verisi backend üzerinden gelir (Dumb Client)
//  iOS hiçbir dış API'ye direkt bağlanmaz.
//

import Foundation
import Combine

// MARK: - Response Models

struct MarketPricesResponse: Decodable {
    let data: [String: Double]
    /// X227 (Server X226): coin başına Binance tiki + an + eşik. Tik yok / eşikten eski coin burada YOK.
    /// Alan yoksa (eski Server) yedek yazılmaz — `data` yedek olarak okunmaz (an taşımaz).
    let olcum: [String: YedekFiyat.Olcum]?
}

struct MarketChartResponse: Decodable {
    let data: [[Double]] // [[timestamp, price], ...]
}

struct MarketTickersResponse: Decodable {
    let data: [MarketTicker]
}

struct MarketTicker: Decodable, Identifiable {
    var id: String { symbol }
    let symbol: String
    let name: String
    let image: String?
    let currentPrice: Double
    let high24h: Double?
    let low24h: Double?
    let priceChange24h: Double?
    let priceChangePercentage24h: Double?
    let priceChangePercentage1h: Double?
    let priceChangePercentage7d: Double?
    let totalVolume: Double?
    let marketCap: Double?
    /// K163 (c) · Server EKLEME alanları (Binance `ticker/24hr`): kayan 24 saat penceresinin açılışı + başı (ms). İkisi
    /// birlikte var ya da yok; coin Binance akışında yoksa / Binance okunamadıysa / eski Server'da YOK (d).
    let open24h: Double?
    let open24hAt: Double?

    /// K163 (c): Binance açılışı (ikisi birlikte ve geçerliyse), yoksa `nil` → liste bugünkü yüzdede kalır.
    var binanceAcilis: Double? { SK24SaatDegisim.binanceAcilis(open24h, open24hAt) }
    /// X350: CoinGecko referansı tek başına (`currentPrice − priceChange24h`) — Binance açılışı depoda yaşlanıp bırakılınca
    /// başlığın döneceği referans (K163 d). Fiyat olarak `lastPrice`'a / depoya yazılmaz (X227).
    var cgReferans: Double? { SK24SaatDegisim.referans(anlik: currentPrice, degisim: priceChange24h) }
    /// X306 · K163: 24 saat önceki fiyat — Binance açılışı varsa o, yoksa CoinGecko tanımı (`currentPrice − priceChange24h`).
    /// Yalnız 24 sa değişimin referansı; fiyat olarak `lastPrice`'a / depoya yazılmaz (X227).
    var gun24Referans: Double? { SK24SaatDegisim.referans(acilis: open24h, acilisAn: open24hAt, anlik: currentPrice, degisim: priceChange24h) }
}

struct MarketCoinInfoResponse: Decodable {
    let data: MarketCoinInfo
}

struct MarketCoinInfo: Decodable {
    let symbol: String
    let name: String
    let description: String
    let image: String
}

// MARK: - Service

final class MarketService {
    static let shared = MarketService()
    private let client = APIClient()
    private init() {}

    /// Tüm coinlerin anlık fiyatları
    func getPrices(bearerToken: String) -> AnyPublisher<MarketPricesResponse, APIError> {
        let endpoint = Endpoint(path: "/market/prices", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    /// Fiyat grafiği
    func getChart(symbol: String, interval: String = "1D", bearerToken: String) -> AnyPublisher<MarketChartResponse, APIError> {
        let endpoint = Endpoint(
            path: "/market/chart",
            method: .GET,
            queryItems: [
                URLQueryItem(name: "symbol", value: symbol),
                URLQueryItem(name: "interval", value: interval)
            ]
        )
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    /// 24h ticker stats
    func getTickers(bearerToken: String) -> AnyPublisher<MarketTickersResponse, APIError> {
        let endpoint = Endpoint(path: "/market/tickers", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    /// Coin bilgisi/açıklaması
    func getCoinInfo(symbol: String, bearerToken: String) -> AnyPublisher<MarketCoinInfoResponse, APIError> {
        let endpoint = Endpoint(path: "/market/coins/\(symbol)", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
