import Foundation

@MainActor
final class CoinStatsViewModel: ObservableObject {
    @Published var change5m: Double = 0
    @Published var change1h: Double = 0
    @Published var change6h: Double = 0
    @Published var change24h: Double = 0
    @Published var vol5m: Double = 0
    @Published var netVol: Double = 0
    @Published var buyRatio: Double = 0.5
    @Published var travers24h: Int = 0
    @Published var isLoading: Bool = false

    private let service = BinanceService()

    func load(symbol: String) {
        isLoading = true
        let group = DispatchGroup()

        // 5m change + vol + netVol + buyRatio
        group.enter()
        service.fetchKlines(symbol: symbol, interval: "5m", limit: 2) { [weak self] result in
            DispatchQueue.main.async {
                if case .success(let candles) = result, candles.count == 2 {
                    let prev = candles[0].close
                    let curr = candles[1].close
                    self?.change5m = prev != 0 ? (curr - prev) / prev * 100 : 0

                    let last = candles[1]
                    self?.vol5m = last.quoteVolume
                    let sellVol = last.quoteVolume - last.takerBuyQuoteVolume
                    self?.netVol = last.takerBuyQuoteVolume - sellVol
                    self?.buyRatio = last.quoteVolume != 0
                        ? last.takerBuyQuoteVolume / last.quoteVolume
                        : 0.5
                }
                group.leave()
            }
        }

        // 1h change
        group.enter()
        service.fetchKlines(symbol: symbol, interval: "1h", limit: 2) { [weak self] result in
            DispatchQueue.main.async {
                if case .success(let candles) = result, candles.count == 2 {
                    let prev = candles[0].close
                    let curr = candles[1].close
                    self?.change1h = prev != 0 ? (curr - prev) / prev * 100 : 0
                }
                group.leave()
            }
        }

        // 6h change
        group.enter()
        service.fetchKlines(symbol: symbol, interval: "6h", limit: 2) { [weak self] result in
            DispatchQueue.main.async {
                if case .success(let candles) = result, candles.count == 2 {
                    let prev = candles[0].close
                    let curr = candles[1].close
                    self?.change6h = prev != 0 ? (curr - prev) / prev * 100 : 0
                }
                group.leave()
            }
        }

        // 24h change + travers (count)
        group.enter()
        service.fetch24hTicker(symbol: symbol) { [weak self] result in
            DispatchQueue.main.async {
                if case .success(let ticker) = result {
                    self?.change24h = Double(ticker.priceChangePercent) ?? 0
                    self?.travers24h = ticker.count
                }
                group.leave()
            }
        }

        group.notify(queue: .main) { [weak self] in
            self?.isLoading = false
        }
    }
}
