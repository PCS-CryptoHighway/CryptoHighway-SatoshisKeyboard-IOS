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

    /// 2026-05-03 — KRİTİK BUG FIX: önceden iki init vardı, default `init()`
    /// SADECE listenToLivePrices çağırıyordu, listenToPriceStore ÇAĞRILMIYORDU.
    /// AppCoordinator `MarketViewModel()` default init kullandığı için PriceStore
    /// observer hiç kurulmuyordu → backend fiyat publishi PriceStore'a inse
    /// bile chart/lastPrice GÜNCELLENMİYORDU. Tek init'e merge edildi:
    /// hem WS direkt observer'ı (listenToLivePrices) hem PriceStore observer'ı
    /// (listenToPriceStore) her instance'da çağrılır.
    init() {
        listenToLivePrices()
        listenToPriceStore()
    }

    /// 2026-05-02 — PriceStore.$tickers observer. PriceTickService 500ms
    /// polling ile PriceStore güncellenir; bu observer son candle'ı PriceStore
    /// fiyatından besler. WS reliable çalışmadığında bile chart canlı kalır.
    /// Çift kayıt önleme: aynı `lastPrice`'a ikinci kez yazma yapılmaz.
    private func listenToPriceStore() {
        PriceStore.shared.$tickers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] tickers in
                guard let self, !self.symbol.isEmpty else { return }
                guard let data = tickers[self.symbol] else { return }
                let price = data.price
                guard price > 0, price != self.lastPrice else { return }

                self.lastPrice = price

                if let lastIndex = self.candles.indices.last {
                    let c = self.candles[lastIndex]
                    self.candles[lastIndex] = Candle(
                        openTime: c.openTime,
                        open: c.open,
                        high: max(c.high, price),
                        low: c.low > 0 ? min(c.low, price) : price,
                        close: price,
                        volume: c.volume,
                        quoteVolume: c.quoteVolume,
                        closeTime: c.closeTime,
                        takerBuyQuoteVolume: c.takerBuyQuoteVolume
                    )
                }
            }
            .store(in: &cancellables)
    }

    /// WebSocket'ten gelen canlı fiyat güncellemelerini dinle.
    /// 2026-05-02 — Anlık chart güncellemesi için son candle'ın close/high/low
    /// alanları da WS fiyatıyla yenilenir. TradingChart.updateLast(candle:)
    /// `candles.last != coordinator.lastCandle` farkını yakalayıp incremental
    /// render eder → kullanıcı saniyelik tick'leri grafikte görür.
    /// Backend `marketPriceUpdates` payload'u ~ saniyelik frekansta geliyor.
    private func listenToLivePrices() {
        RealTimeCenter.shared.service.marketPriceUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] prices in
                guard let self, !self.symbol.isEmpty else { return }
                guard let price = prices[self.symbol] else { return }

                self.lastPrice = price

                // Son candle'ı tick'le güncelle. open/openTime sabit; high/low
                // tick aralığında genişler; close anlık fiyat olur.
                if let lastIndex = self.candles.indices.last {
                    let c = self.candles[lastIndex]
                    self.candles[lastIndex] = Candle(
                        openTime: c.openTime,
                        open: c.open,
                        high: max(c.high, price),
                        low: c.low > 0 ? min(c.low, price) : price,
                        close: price,
                        volume: c.volume,
                        quoteVolume: c.quoteVolume,
                        closeTime: c.closeTime,
                        takerBuyQuoteVolume: c.takerBuyQuoteVolume
                    )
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
