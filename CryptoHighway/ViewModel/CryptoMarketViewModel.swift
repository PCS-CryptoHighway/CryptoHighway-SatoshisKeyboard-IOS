import Foundation
import Combine

class CryptoMarketViewModel: ObservableObject {
    @Published var candles: [Candle] = []
    private let svc = BinanceService()
    
    init() {
        loadData()
    }
    
    func loadData() {
        svc.fetchKlines(symbol: "ETHUSDT", interval: "5m", limit: 200) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let candles):
                    self?.candles = candles
                    print("candles", candles.count)
                case .failure(let e):
                    print("err", e)
                }
            }
        }
    }
}
