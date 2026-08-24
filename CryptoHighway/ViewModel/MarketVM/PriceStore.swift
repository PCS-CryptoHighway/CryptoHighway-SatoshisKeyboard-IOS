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

    /// 🔴 YAYIN SAYACI (2026-08-24) — `PriceStore.shared` global singleton
    /// ve `@Published var tickers` sözlüğü. Her `tickers[k] = v` ataması bir
    /// `objectWillChange` yayınıdır ve o yayını gözleyen HER view'ın
    /// `body`si yeniden hesaplanır.
    ///
    /// `listenToBackendPrices` gelen her mesajda `for` döngüsünde HER coin
    /// için `updatePrice(base) + updatePrice(base+USDT)` çağırıyor — yani
    /// N coin taşıyan bir mesaj **2N yayın** üretir. Uzun oturumda backend
    /// daha çok tick gönderirse yayın sayısı da lineer artar.
    ///
    /// Hipotez: prod'da Terminal `uzun` faz hitch = 133 ms/s (26× eşik),
    /// birikme deseni gösteriyor. Kaynak buysa bu sayaç yüksek çıkar; değilse
    /// hipotez çürür ve BLOK B başka yere hedeflenir. Bu alan `FpsTracker`
    /// tarafından okunur ve `perf_sample.priceStorePublishes` olarak gönderilir.
    /// ⚠ SAYAÇ, DAVRANIŞ DEĞİL: sayı görsel bir şey değiştirmez, yalnız
    /// hipoteze kanıt üretir.
    private(set) var yayinSayaci: Int = 0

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
        // Sözlük atamasının ARDINDAN sayaç: `@Published` `willSet` çağrısı
        // zaten yapıldı, biz onu YAKALIYORUZ. Bu satır bir yayın DAHA üretmez
        // (Int değişkeni `@Published` DEĞİL) — yalnız sayar.
        yayinSayaci &+= 1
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
