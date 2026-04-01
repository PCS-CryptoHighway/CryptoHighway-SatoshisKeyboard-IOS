import Foundation

struct AggTrade: Identifiable {
    let id: Int64
    let price: Double
    let qty: Double
    let quoteQty: Double    // price * qty (USDT volume)
    let time: TimeInterval  // seconds
    let isBuy: Bool         // false = buyer maker → sell, true = buy
}

@MainActor
final class LiveFeedViewModel: ObservableObject {
    @Published var trades: [AggTrade] = []

    private let service = BinanceService()
    private let maxCount = 50

    func start(symbol: String) {
        service.connectAggTrade(symbol: symbol) { [weak self] json in
            guard
                let self,
                let idRaw   = json["a"] as? Int64    ?? (json["a"] as? NSNumber)?.int64Value,
                let pStr    = json["p"] as? String,
                let qStr    = json["q"] as? String,
                let timeMs  = json["T"] as? Int64    ?? (json["T"] as? NSNumber)?.int64Value,
                let maker   = json["m"] as? Bool,
                let price   = Double(pStr),
                let qty     = Double(qStr)
            else { return }

            let trade = AggTrade(
                id: idRaw,
                price: price,
                qty: qty,
                quoteQty: price * qty,
                time: TimeInterval(timeMs) / 1000.0,
                isBuy: !maker
            )

            Task { @MainActor in
                self.trades.insert(trade, at: 0)
                if self.trades.count > self.maxCount {
                    self.trades.removeLast()
                }
            }
        }
    }

    func stop() {
        service.disconnectAggTrade()
    }
}
