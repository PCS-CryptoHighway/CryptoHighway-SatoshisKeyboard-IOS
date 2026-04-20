//
//  MarketViewModel.swift — Dumb Client
//  CryptoHighway
//
//  Tüm fiyat verisi backend proxy üzerinden gelir.
//  iOS hiçbir dış API'ye direkt bağlanmaz.
//

import Combine
import Foundation

@MainActor
final class MarketViewModel: ObservableObject {
    @Published var candles: [Candle] = []
    @Published var isLoading = false
    @Published var lastError: String?

    @Published var allTickers: [Ticker24h] = []
    @Published var isLoadingTickers = false

    @Published var lastPrice: Double = 0
    @Published var dayChange: Double = 0
    @Published var dayChangePct: Double = 0
    @Published var day24High: Double = 0
    @Published var day24Low: Double = 0
    @Published var day24Vol: Double = 0

    private var symbol: String = "BTC"
    private var interval: String = "1D"
    private var isStarted = false
    private var cancellables = Set<AnyCancellable>()

    init() {
        listenToLivePrices()
    }
    init(service: Any? = nil) {
        listenToLivePrices()
    }

    /// WebSocket'ten gelen canlı fiyat güncellemelerini dinle
    private func listenToLivePrices() {
        RealTimeCenter.shared.service.marketPriceUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] prices in
                guard let self, !self.symbol.isEmpty else { return }
                if let price = prices[self.symbol] {
                    self.lastPrice = price
                }
            }
            .store(in: &cancellables)
    }

    /// Backend'den chart verisi al
    func start(
        symbol: String = "BTCUSDT",
        interval: String = "1D",
        forceRefresh: Bool = false
    ) {
        // BTCUSDT → BTC
        let cleanSymbol = symbol
            .replacingOccurrences(of: "USDT", with: "")
            .replacingOccurrences(of: "USD", with: "")
            .replacingOccurrences(of: "P1X", with: "")

        self.symbol = cleanSymbol
        self.interval = interval
        self.isStarted = true
        self.isLoading = true
        self.lastError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketService.shared.getChart(symbol: cleanSymbol, interval: interval, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.lastError = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                // [[timestamp, price], ...] → Candle array
                self.candles = response.data.map { point in
                    let ts = point[0] / 1000.0
                    let price = point[1]
                    return Candle(
                        openTime: ts,
                        open: price, high: price, low: price, close: price,
                        volume: 0, quoteVolume: 0,
                        closeTime: ts, takerBuyQuoteVolume: 0
                    )
                }
                if let lastCandle = self.candles.last {
                    self.lastPrice = lastCandle.close
                    PriceStore.shared.manualUpdate(
                        symbol: self.symbol + "USDT",
                        price: lastCandle.close
                    )
                }
            }
            .store(in: &cancellables)

        // 24h ticker stats
        loadTickerStats(for: cleanSymbol)
    }

    nonisolated func stop() {
        Task { @MainActor [weak self] in
            self?.isStarted = false
            self?.cancellables.removeAll()
        }
    }

    func fetchAllTickers() {
        guard !isLoadingTickers else { return }
        isLoadingTickers = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketService.shared.getTickers(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoadingTickers = false
            } receiveValue: { [weak self] response in
                self?.allTickers = response.data.map { ticker in
                    Ticker24h(
                        symbol: ticker.symbol + "USDT",
                        priceChange: String(ticker.priceChange24h ?? 0),
                        priceChangePercent: String(ticker.priceChangePercentage24h ?? 0),
                        lastPrice: String(ticker.currentPrice),
                        highPrice: String(ticker.high24h ?? 0),
                        lowPrice: String(ticker.low24h ?? 0),
                        volume: String(ticker.totalVolume ?? 0),
                        quoteVolume: String(ticker.totalVolume ?? 0)
                    )
                }
            }
            .store(in: &cancellables)
    }

    private func loadTickerStats(for symbol: String) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketService.shared.getTickers(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] response in
                guard let self else { return }
                if let ticker = response.data.first(where: { $0.symbol == symbol }) {
                    self.lastPrice = ticker.currentPrice
                    self.dayChange = ticker.priceChange24h ?? 0
                    self.dayChangePct = ticker.priceChangePercentage24h ?? 0
                    self.day24High = ticker.high24h ?? 0
                    self.day24Low = ticker.low24h ?? 0
                    self.day24Vol = ticker.totalVolume ?? 0
                    PriceStore.shared.manualUpdate(
                        symbol: symbol + "USDT",
                        price: ticker.currentPrice
                    )
                }
            }
            .store(in: &cancellables)
    }
}
