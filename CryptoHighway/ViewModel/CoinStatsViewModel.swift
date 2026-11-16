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
    /// X346: `nil` = bilinmiyor (sunucu vermedi / istek düştü / 5m · 6h kaynağı yok) — kart «—» basar, 0 değil.
    @Published var change5m: Double?
    @Published var change1h: Double?
    @Published var change6h: Double?
    @Published var change24h: Double?
    /// X351: bu dört alanın KAYNAĞI YOK — `/market/tickers` yalnız 24 sa toplam hacmi (`totalVolume`) taşır; 5 dk hacim,
    /// net hacim, alış oranı, işlem adedi hiçbir uçta yok (11-16 ölçüldü). Eskiden hiç yazılmayan varsayılanlar
    /// (`0` · `0` · `0.5` · `0`) kartta «$0» · «$0» · «50.0% Buy / 50.0% Sell» · «0» diye gerçek sayı gibi basılıyordu.
    /// `nil` = bilinmiyor → kart «—» soluk. Kaynak gelince buraya yazılır; kart değişmez.
    @Published var vol5m: Double?
    @Published var netVol: Double?
    @Published var buyRatio: Double?
    @Published var travers24h: Int?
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
                    self.change1h = ticker.priceChangePercentage1h
                    self.change24h = ticker.priceChangePercentage24h
                    // Hüküm süpürmesi (ZeroLaw): 6h/5m sunucudan GELMİYOR —
                    // 24h/4 ve 1h/12 türetimi uydurma sayıydı. Kaynağı olmayan
                    // sayı basılmaz; kart «—» gösterir (X346: önceden 0 yazılıyor, kart yeşil «0.00%» basıyordu).
                    self.change6h = nil
                    self.change5m = nil
                }
            }
            .store(in: &cancellables)
    }
}
