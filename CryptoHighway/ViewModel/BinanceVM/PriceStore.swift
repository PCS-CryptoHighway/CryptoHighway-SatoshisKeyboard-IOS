import Foundation
import Combine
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
                
                // Tekil sembol güncellemesi (c: close price, s: symbol, P: percent)
                if let symbol = (event["s"] as? String)?.uppercased(),
                   let priceStr = event["c"] as? String,
                   let price = Double(priceStr) {
                    
                    let pctStr = event["P"] as? String
                    let pct = Double(pctStr ?? "0") ?? 0
                    
                    self.updatePrice(symbol: symbol, price: price, pct: pct)
                }
            }
        }
    }
    
    // Fiyat güncelleme ve yön belirleme mantığı (RN'deki directionRef mantığı)
    func updatePrice(symbol: String, price: Double, pct: Double) {
        let oldData = tickers[symbol]
        var newDirection: PriceDirection = .neutral
        
        if let oldPrice = oldData?.price {
            if price > oldPrice { newDirection = .up }
            else if price < oldPrice { newDirection = .down }
            else { newDirection = oldData?.direction ?? .neutral } // Değişmediyse eski yönü koru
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
}
