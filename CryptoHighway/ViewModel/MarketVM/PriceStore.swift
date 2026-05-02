//
//  PriceStore.swift
//  CryptoHighway
//
//  Fiyat verisi backend WebSocket'ten gelir (market:price_update)
//  iOS hiçbir dış API'ye direkt bağlanmaz (Dumb Client)
//

import Combine
import Foundation
import SwiftUI

struct TickerData: Equatable {
    var price: Double
    var changePercent: Double
    var direction: PriceDirection = .neutral
}

enum PriceDirection {
    case up, down, neutral
}

extension PriceDirection {
    var color: Color {
        switch self {
        case .up: return .colorPrimary1
        case .down: return .colorError
        case .neutral: return .colorTextDark
        }
    }
}

@MainActor
final class PriceStore: ObservableObject {
    static let shared = PriceStore()

    @Published var tickers: [String: TickerData] = [:]

    private var cancellables = Set<AnyCancellable>()

    private init() {
        listenToBackendPrices()
    }

    /// Backend WebSocket'ten gelen market:price_update mesajlarını dinle.
    /// 2026-05-02 — Hem `BTC` hem `BTCUSDT` formuna yaz: PositionsViewModel
    /// "BTC" lookup yapar, MarketViewModel.listenToPriceStore self.symbol
    /// "BTC" formatında, eski USDT-formatted leaf'ler "BTCUSDT" formatında
    /// — her iki path da match eder.
    private func listenToBackendPrices() {
        RealTimeCenter.shared.service.marketPriceUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] prices in
                guard let self else { return }
                for (symbol, price) in prices {
                    let upper = symbol.uppercased()
                    let base = upper
                        .replacingOccurrences(of: "USDT", with: "")
                        .replacingOccurrences(of: "USD", with: "")
                    guard !base.isEmpty, price > 0 else { continue }
                    let pct = self.tickers[base]?.changePercent ?? 0
                    self.updatePrice(symbol: base, price: price, pct: pct)
                    self.updatePrice(symbol: base + "USDT", price: price, pct: pct)
                }
            }
            .store(in: &cancellables)
    }

    func updatePrice(symbol: String, price: Double, pct: Double) {
        let oldData = tickers[symbol]
        var newDirection: PriceDirection = .neutral

        if let oldPrice = oldData?.price {
            if price > oldPrice {
                newDirection = .up
            } else if price < oldPrice {
                newDirection = .down
            } else {
                newDirection = oldData?.direction ?? .neutral
            }
        }

        tickers[symbol] = TickerData(
            price: price,
            changePercent: pct,
            direction: newDirection
        )
    }

    func manualUpdate(symbol: String, price: Double) {
        let currentPct = tickers[symbol]?.changePercent ?? 0
        updatePrice(symbol: symbol, price: price, pct: currentPct)
    }

    func updateWithTickers(_ list: [Ticker24h]) {
        for item in list {
            if let price = Double(item.lastPrice),
               let pct = Double(item.priceChangePercent) {
                self.updatePrice(symbol: item.symbol, price: price, pct: pct)
            }
        }
    }
}
