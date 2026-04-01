import Combine
import Foundation

@MainActor
public final class BinanceViewModel: ObservableObject {
    // Yayına açık veri: SwiftUI grafiğine bunu bağla
    @Published public private(set) var candles: [Candle] = []
    @Published public private(set) var isLoading = false
    @Published public private(set) var lastError: String?

    @Published public private(set) var allTickers: [Ticker24h] = []
    @Published public private(set) var isLoadingTickers = false

    @Published public private(set) var lastPrice: Double = 0
    @Published public private(set) var dayChange: Double = 0
    @Published public private(set) var dayChangePct: Double = 0
    @Published public private(set) var day24High: Double = 0
    @Published public private(set) var day24Low: Double = 0
    @Published public private(set) var day24Vol: Double = 0

    private let service: BinanceService
    private var symbol: String = "BTCUSDT"
    private var interval: String = "1m"
    public var currentInterval: String { interval }
    private var backfillLimit: Int = 200
    private var isStarted = false
    private var stopCalledOnce = false

    /// `stop()` çağrıldığı anda senkron olarak set edilir (nonisolated erişim için).
    /// MainActor kuyruğundaki in-flight callback'lerin hâlâ çalışmasını engeller.
    private nonisolated(unsafe) var isForceStopped: Bool = false

    private var backfillTask: Task<Void, Never>?
    private var sessionID = UUID()

    public init(service: BinanceService = BinanceService()) {
        self.service = service
    }

    /// ViewModel'i başlat: önce REST backfill, sonra WebSocket'e bağlan
    public func start(
        symbol: String = "BTCUSDT",
        interval: String = "1m",
        backfillLimit: Int = 200,
        forceRefresh: Bool = false
    ) {
        isForceStopped = false
        if stopCalledOnce {
            stopCalledOnce = false
        }

        // aynı parametreyle tekrar çağrılınca bloklamak istiyorsan burada kıyas yapabilirsin
        if !forceRefresh, isStarted, symbol == self.symbol,
            interval == self.interval,
            backfillLimit == self.backfillLimit
        {
            return
        }
        isStarted = true
        self.symbol = symbol
        self.interval = interval
        self.backfillLimit = backfillLimit

        // 1) Temiz başla → eski veri anlık görünmesin
        candles.removeAll()
        isLoading = true
        lastError = nil

        // 2) Yeni oturum kimliği → geç gelen WS/REST mesajlarını yok say
        sessionID = UUID()

        // varsa eski backfill'i iptal et
        backfillTask?.cancel()
        backfillTask = Task { [weak self] in
            guard let self else { return }
            await self.loadBackfill(for: self.sessionID)
            await self.connectWS(for: self.sessionID)
            await self.connectTickerWS(for: self.sessionID)
        }
    }

    /// Durdur (ör. ekran kapanırken) - NONISOLATED!
    nonisolated public func stop() {
        // Senkron flag: kuyruktaki in-flight MainActor Task'ları hemen durur.
        isForceStopped = true
        service.disconnectTicker()
        service.disconnectKline()

        Task { @MainActor [weak self] in
            guard let self else { return }
            guard !self.stopCalledOnce else { return }
            self.stopCalledOnce = true
            self.isStarted = false
            self.backfillTask?.cancel()
            self.backfillTask = nil
        }
    }

    public func fetchAllTickers() {
        guard !isLoadingTickers else { return }
        isLoadingTickers = true
        service.fetchAll24hTickers { [weak self] result in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isLoadingTickers = false
                if case .success(let tickers) = result {
                    self.allTickers = tickers
                        .filter { $0.symbol.hasSuffix("USDT") }
                        .sorted { (Double($0.quoteVolume) ?? 0) > (Double($1.quoteVolume) ?? 0) }
                }
            }
        }
    }

    deinit {
        service.disconnectKline()
    }

    // MARK: - Private

    private func loadBackfill(for sid: UUID) async {
        do {
            let result = try await fetchKlinesAsync(
                symbol: symbol,
                interval: interval,
                limit: backfillLimit
            )
            // Oturum değiştiyse veya durdurulduysa dokunma
            guard isStarted, sid == sessionID, !stopCalledOnce else { return }
            self.candles = result
        } catch {
            guard isStarted, sid == sessionID, !stopCalledOnce else { return }
            self.lastError = "Backfill failed: \(error.localizedDescription)"
        }
        guard isStarted, sid == sessionID, !stopCalledOnce else { return }
        self.isLoading = false
    }

    private func connectWS(for sid: UUID) async {
        service.connectKline(symbol: symbol, interval: interval) {
            [weak self] json in
            guard let self, !self.isForceStopped else { return }
            Task { @MainActor [weak self] in
                guard let self, !self.isForceStopped else { return }
                guard self.isStarted, sid == self.sessionID,
                    !self.stopCalledOnce
                else { return }
                self.handleKlineEvent(json)
            }
        }
    }

    /// REST completion -> async/await köprüsü
    private func fetchKlinesAsync(symbol: String, interval: String, limit: Int)
        async throws -> [Candle]
    {
        try await withCheckedThrowingContinuation { continuation in
            service.fetchKlines(
                symbol: symbol,
                interval: interval,
                limit: limit
            ) { result in
                switch result {
                case .success(let data):
                    continuation.resume(returning: data)
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    /// Binance WS mesajını işler; `k` içinde OHLC var
    private func handleKlineEvent(_ payload: [String: Any]) {
        guard isStarted, !stopCalledOnce else { return }
        guard
            let k = payload["k"] as? [String: Any],
            let openTimeMs = (k["t"] as? NSNumber)?.doubleValue ?? k["t"]
                as? Double,
            let closeTimeMs = (k["T"] as? NSNumber)?.doubleValue ?? k["T"]
                as? Double,
            let oStr = k["o"] as? String,
            let hStr = k["h"] as? String,
            let lStr = k["l"] as? String,
            let cStr = k["c"] as? String,
            let vStr = k["v"] as? String,
            let qStr = k["q"] as? String
        else { return }

        let newCandle = Candle(
            openTime: openTimeMs / 1000.0,
            open: Double(oStr) ?? 0,
            high: Double(hStr) ?? 0,
            low: Double(lStr) ?? 0,
            close: Double(cStr) ?? 0,
            volume: Double(vStr) ?? 0,
            quoteVolume: Double(qStr) ?? 0,
            closeTime: closeTimeMs / 1000.0,
            takerBuyQuoteVolume: 0
        )

        // Son kontrol - değiştirmeden önce
        guard isStarted, !stopCalledOnce else { return }

        if let lastIdx = candles.lastIndex(where: {
            $0.openTime == newCandle.openTime
        }) {
            candles[lastIdx] = newCandle
        } else {
            candles.append(newCandle)
        }

        self.lastPrice = newCandle.close
        PriceStore.shared.manualUpdate(symbol: self.symbol, price: newCandle.close)
    }

    private func connectTickerWS(for sid: UUID) async {
        service.connectTicker(symbol: symbol) { [weak self] json in
            guard let self, !self.isForceStopped else { return }
            Task { @MainActor [weak self] in
                guard let self, !self.isForceStopped else { return }
                guard self.isStarted, sid == self.sessionID, !self.stopCalledOnce else { return }
                self.handleTickerEvent(json)
            }
        }
    }

    private func handleTickerEvent(_ json: [String: Any]) {
        if let c = json["c"] as? String { self.lastPrice  = Double(c) ?? self.lastPrice }
        if let p = json["p"] as? String { self.dayChange  = Double(p) ?? self.dayChange }
        if let P = json["P"] as? String { self.dayChangePct = Double(P) ?? self.dayChangePct }
        if let h = json["h"] as? String { self.day24High  = Double(h) ?? self.day24High }
        if let l = json["l"] as? String { self.day24Low   = Double(l) ?? self.day24Low }
        if let q = json["q"] as? String { self.day24Vol   = Double(q) ?? self.day24Vol }
        PriceStore.shared.manualUpdate(symbol: self.symbol, price: self.lastPrice)
    }
}
