//
//  CoinStatsViewModel.swift
//  CryptoHighway
//
//  Coin stats — backend proxy üzerinden (Dumb Client)
//

import Foundation
import Combine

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

    private var cancellables = Set<AnyCancellable>()

    func load(symbol: String) {
        isLoading = true

        let cleanSymbol = symbol
            .replacingOccurrences(of: "USDT", with: "")
            .replacingOccurrences(of: "USD", with: "")

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketService.shared.getTickers(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
            } receiveValue: { [weak self] response in
                guard let self else { return }
                if let ticker = response.data.first(where: { $0.symbol == cleanSymbol }) {
                    self.change1h = ticker.priceChangePercentage1h ?? 0
                    self.change24h = ticker.priceChangePercentage24h ?? 0
                    self.change6h = (ticker.priceChangePercentage24h ?? 0) / 4 // yaklaşık
                    self.change5m = (ticker.priceChangePercentage1h ?? 0) / 12 // yaklaşık
                    self.vol5m = (ticker.totalVolume ?? 0) / 288 // günlük / 288 (5dk periyot)
                }
            }
            .store(in: &cancellables)
    }
}
