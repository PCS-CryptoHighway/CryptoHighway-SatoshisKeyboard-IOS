import Foundation
import Combine

class CryptoMarketViewModel: ObservableObject {
    @Published var candles: [Candle] = []
    private var cancellables = Set<AnyCancellable>()

    init() {
        loadData()
    }

    func loadData() {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketService.shared.getChart(symbol: "ETH", interval: "1D", bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] response in
                self?.candles = response.data.map { point in
                    let ts = point[0] / 1000.0
                    let price = point[1]
                    return Candle(
                        openTime: ts,
                        open: price, high: price, low: price, close: price,
                        volume: 0, quoteVolume: 0,
                        closeTime: ts, takerBuyQuoteVolume: 0
                    )
                }
            }
            .store(in: &cancellables)
    }
}
