import Combine
import Foundation
import SwiftUI

// React Native'deki 'LiveTickerData' karşılığı
struct TickerData: Equatable {
    var price: Double
    var changePercent: Double
    // Fiyat yönünü belirlemek için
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
    // Tüm uygulama buradan okuyacak (Singleton)
    static let shared = PriceStore()

    // Sembol bazlı veri deposu: "BTCUSDT": { price: 90000, ... }
    @Published var tickers: [String: TickerData] = [:]

    private let service = BinanceService()
    private var isConnected = false

    private init() {
        startGlobalStream()
    }

    // Tüm marketi dinleyen tek bir soket (!miniTicker@arr)
    // React Native'deki startStreamForSymbol mantığının toplu hali
    func startGlobalStream() {
        guard !isConnected else { return }
        isConnected = true

        service.connectMiniTicker { [weak self] event in
            Task { @MainActor in
                guard let self = self else { return }

                // Sembolü al
                if let symbol = (event["s"] as? String)?.uppercased(),
                    let closeStr = event["c"] as? String,
                    let closePrice = Double(closeStr)
                {

                    var pct: Double = 0.0
                    if let openStr = event["o"] as? String,
                        let openPrice = Double(openStr),
                        openPrice > 0
                    {
                        // Formül: ((Close - Open) / Open) * 100
                        pct = ((closePrice - openPrice) / openPrice) * 100
                    }

                    self.updatePrice(
                        symbol: symbol,
                        price: closePrice,
                        pct: pct
                    )
                }
            }
        }
    }

    // Fiyat güncelleme ve yön belirleme mantığı (RN'deki directionRef mantığı)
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
            }  // Değişmediyse eski yönü koru
        }

        tickers[symbol] = TickerData(
            price: price,
            changePercent: pct,
            direction: newDirection
        )
    }

    // Detay sayfasındayken BinanceViewModel (kline) daha hızlı veri atarsa burayı güncellesin
    // Böylece detay sayfası ve bottom bar milisaniyesine senkron olur.
    func manualUpdate(symbol: String, price: Double) {
        let currentPct = tickers[symbol]?.changePercent ?? 0
        updatePrice(symbol: symbol, price: price, pct: currentPct)
    }

    func updateWithTickers(_ list: [Ticker24h]) {
        for item in list {
            // String gelen verileri Double'a çeviriyoruz
            if let price = Double(item.lastPrice),
                let pct = Double(item.priceChangePercent)
            {

                // Sizin mevcut updatePrice fonksiyonunuzu kullanıyoruz.
                // Böylece "direction" (fiyat yönü/rengi) mantığı otomatik çalışır.
                self.updatePrice(symbol: item.symbol, price: price, pct: pct)
            }
        }
    }
}
