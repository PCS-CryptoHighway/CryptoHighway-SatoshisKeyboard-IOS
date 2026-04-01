// BinanceService.swift
import Foundation

// MARK: - Models

public struct Candle: Identifiable, Equatable {
    public var id = UUID().uuidString
    public var openTime: TimeInterval
    public let open: Double
    public let high: Double
    public let low: Double
    public let close: Double
    public let volume: Double
    public let quoteVolume: Double
    public let closeTime: TimeInterval
    public let takerBuyQuoteVolume: Double   // index 10 — taker buy quote asset vol
    public var day: Date { Date(timeIntervalSince1970: openTime) }
}

public struct Ticker24h: Decodable {
    public let symbol: String
    public let lastPrice: String
    public let priceChange: String
    public let priceChangePercent: String
    public let openPrice: String
    public let highPrice: String
    public let lowPrice: String
    public let volume: String
    public let quoteVolume: String
    public let count: Int           // 24h trade count (travers)
}

//MARK: Exchange Info
public struct ExchangeInfo: Decodable {
    public struct SymbolInfo: Decodable {
        public let symbol: String
        public let status: String
        public let baseAsset: String
        public let quoteAsset: String
    }
    public let symbols: [SymbolInfo]
}

// MARK: - Service

public final class BinanceService {
    private let restBase = "https://api.binance.com"
    private let streamBase = "wss://stream.binance.com:9443"

    // Ayrı WS task’ları (çakışma engeli)
    private var klineTask: URLSessionWebSocketTask?
    private var miniTickerTask: URLSessionWebSocketTask?
    private var tickerTask: URLSessionWebSocketTask?
    private var aggTradeTask: URLSessionWebSocketTask?

    // Tek URLSession yeterli
    private lazy var session: URLSession = {
        URLSession(configuration: .default)
    }()

    // Keep-alive için basit ping
    private var pingTimerKline: Timer?
    private var pingTimerMini: Timer?
    private var pingTimerTicker: Timer?
    private var pingTimerAggTrade: Timer?

    public init() {}

    deinit { disconnectAll() }

    // MARK: - REST

    /// Kline backfill (REST)
    public func fetchKlines(
        symbol: String = "BTCUSDT",
        interval: String = "1m",
        limit: Int = 500,
        startTime: Int64? = nil,
        endTime: Int64? = nil,
        completion: @escaping (Result<[Candle], Error>) -> Void
    ) {
        var comps = URLComponents(string: "\(restBase)/api/v3/klines")!
        var queryItems = [
            URLQueryItem(name: "symbol", value: symbol),
            URLQueryItem(name: "interval", value: interval),
            URLQueryItem(name: "limit", value: "\(limit)"),
        ]
        if let s = startTime {
            queryItems.append(URLQueryItem(name: "startTime", value: "\(s)"))
        }
        if let e = endTime {
            queryItems.append(URLQueryItem(name: "endTime", value: "\(e)"))
        }
        comps.queryItems = queryItems

        let req = URLRequest(url: comps.url!)
        let task = session.dataTask(with: req) { data, _, err in
            if let err = err {
                completion(.failure(err))
                return
            }
            guard let data = data else {
                completion(.failure(NSError(domain: "no-data", code: 0)))
                return
            }
            do {
                guard
                    let arr = try JSONSerialization.jsonObject(with: data)
                        as? [[Any]]
                else {
                    completion(
                        .failure(NSError(domain: "parse-error", code: 0))
                    )
                    return
                }
                let candles = arr.compactMap { item -> Candle? in
                    guard item.count >= 12,
                        let openTimeMs = (item[0] as? NSNumber)?.doubleValue
                            ?? item[0] as? Double,
                        let openStr = item[1] as? String,
                        let highStr = item[2] as? String,
                        let lowStr = item[3] as? String,
                        let closeStr = item[4] as? String,
                        let volStr = item[5] as? String,
                        let closeTimeMs = (item[6] as? NSNumber)?.doubleValue
                            ?? item[6] as? Double,
                        let qVolStr = item[7] as? String
                    else { return nil }

                    let takerBuyQVol = (item[10] as? String).flatMap(Double.init) ?? 0

                    return Candle(
                        openTime: openTimeMs / 1000.0,
                        open: Double(openStr) ?? 0,
                        high: Double(highStr) ?? 0,
                        low: Double(lowStr) ?? 0,
                        close: Double(closeStr) ?? 0,
                        volume: Double(volStr) ?? 0,
                        quoteVolume: Double(qVolStr) ?? 0,
                        closeTime: closeTimeMs / 1000.0,
                        takerBuyQuoteVolume: takerBuyQVol
                    )
                }
                completion(.success(candles))
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }

    public func fetch24hTicker(
        symbol: String,
        completion: @escaping (Result<Ticker24h, Error>) -> Void
    ) {
        guard
            var comps = URLComponents(string: "\(restBase)/api/v3/ticker/24hr")
        else {
            completion(.failure(NSError(domain: "bad-url", code: 0)))
            return
        }
        comps.queryItems = [URLQueryItem(name: "symbol", value: symbol)]
        guard let url = comps.url else {
            completion(.failure(NSError(domain: "bad-url", code: 1)))
            return
        }
        let task = session.dataTask(with: url) { data, _, err in
            if let err = err {
                completion(.failure(err))
                return
            }
            guard let data = data else {
                completion(.failure(NSError(domain: "no-data", code: 0)))
                return
            }
            do {
                let ticker = try JSONDecoder().decode(
                    Ticker24h.self,
                    from: data
                )
                completion(.success(ticker))
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }

    public func fetchAll24hTickers(
        completion: @escaping (Result<[Ticker24h], Error>) -> Void
    ) {
        // Sembol parametresi olmadan çağrıldığında tüm listeyi döner
        let url = URL(string: "https://api.binance.com/api/v3/ticker/24hr")!

        let task = session.dataTask(with: url) { data, _, err in
            if let err = err {
                completion(.failure(err))
                return
            }
            guard let data = data else {
                completion(.failure(NSError(domain: "no-data", code: 0)))
                return
            }
            do {
                let tickers = try JSONDecoder().decode(
                    [Ticker24h].self,
                    from: data
                )
                completion(.success(tickers))
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }

    // MARK: - WebSocket: Kline (tek sembol)

    public func connectKline(
        symbol: String = "BTCUSDT",
        interval: String = "1m",
        onUpdate: @escaping ([String: Any]) -> Void
    ) {
        disconnectKline()  // sadece kline’ı kapat

        let stream = "\(symbol.lowercased())@kline_\(interval)"
        let url = URL(string: "\(streamBase)/ws/\(stream)")!
        klineTask = session.webSocketTask(with: url)
        klineTask?.resume()

        // keep-alive
        startPingTimer(for: .kline)

        listenKline(onUpdate: onUpdate)
    }

    private func listenKline(onUpdate: @escaping ([String: Any]) -> Void) {
        klineTask?.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let err):
                if !Self.isBenignWS(err) {
                    print("kline ws receive error:", err)
                }
            // İstersen burada retry/backoff ekleyebilirsin
            case .success(let message):
                if let data = message.stringData,
                    let json = try? JSONSerialization.jsonObject(with: data)
                        as? [String: Any]
                {
                    onUpdate(json)
                }
                // devam dinle
                self.listenKline(onUpdate: onUpdate)
            }
        }
    }

    public func disconnectKline() {
        stopPingTimer(.kline)
        klineTask?.cancel(with: .goingAway, reason: nil)
        klineTask = nil
    }

    // MARK: - WebSocket: Ticker (symbol@ticker — real-time 24h stats)

    public func connectTicker(
        symbol: String,
        onUpdate: @escaping ([String: Any]) -> Void
    ) {
        disconnectTicker()
        let url = URL(string: "\(streamBase)/ws/\(symbol.lowercased())@ticker")!
        tickerTask = session.webSocketTask(with: url)
        tickerTask?.resume()
        startPingTimer(for: .ticker)
        listenTicker(onUpdate: onUpdate)
    }

    private func listenTicker(onUpdate: @escaping ([String: Any]) -> Void) {
        tickerTask?.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let err):
                if !Self.isBenignWS(err) { print("ticker ws receive error:", err) }
            case .success(let message):
                if let data = message.stringData,
                   let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
                {
                    onUpdate(json)
                }
                self.listenTicker(onUpdate: onUpdate)
            }
        }
    }

    public func disconnectTicker() {
        stopPingTimer(.ticker)
        tickerTask?.cancel(with: .goingAway, reason: nil)
        tickerTask = nil
    }

    // MARK: - WebSocket: MiniTicker (!miniTicker@arr)

    /// Tüm semboller için miniTicker akışı. `symbols` verirsen sadece o semboller callback’e düşer.
    public func connectMiniTicker(
        symbols: Set<String>? = nil,
        onUpdate: @escaping ([String: Any]) -> Void
    ) {
        disconnectMiniTicker()  // sadece miniTicker’ı kapat

        let url = URL(string: "\(streamBase)/ws/!miniTicker@arr")!
        miniTickerTask = session.webSocketTask(with: url)
        miniTickerTask?.resume()

        // keep-alive
        startPingTimer(for: .mini)

        listenMiniTicker(filter: symbols, onUpdate: onUpdate)
    }

    private func listenMiniTicker(
        filter symbols: Set<String>? = nil,
        onUpdate: @escaping ([String: Any]) -> Void
    ) {
        miniTickerTask?.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let err):
                if !Self.isBenignWS(err) {
                    print("miniTicker ws receive error:", err)
                }
            case .success(let message):
                let parsed: Any?
                if let data = message.stringData {
                    parsed = try? JSONSerialization.jsonObject(with: data)
                } else {
                    parsed = nil
                }

                // 1) Genelde doğrudan dizi gelir
                if let arr = parsed as? [[String: Any]] {
                    for obj in arr {
                        if let sym = (obj["s"] as? String)?.uppercased(),
                            symbols?.contains(sym) ?? true
                        {
                            onUpdate(obj)
                        }
                    }
                }
                // 2) /stream wrapper (pek kullanmıyoruz ama tolerans)
                else if let wrapper = parsed as? [String: Any],
                    let dataArr = wrapper["data"] as? [[String: Any]]
                {
                    for obj in dataArr {
                        if let sym = (obj["s"] as? String)?.uppercased(),
                            symbols?.contains(sym) ?? true
                        {
                            onUpdate(obj)
                        }
                    }
                }
                // 3) Tek obje (nadir)
                else if let obj = parsed as? [String: Any] {
                    if let sym = (obj["s"] as? String)?.uppercased(),
                        symbols?.contains(sym) ?? true
                    {
                        onUpdate(obj)
                    }
                }

                // devam dinle
                self.listenMiniTicker(filter: symbols, onUpdate: onUpdate)
            }
        }
    }

    public func disconnectMiniTicker() {
        stopPingTimer(.mini)
        miniTickerTask?.cancel(with: .goingAway, reason: nil)
        miniTickerTask = nil
    }

    // MARK: - Disconnect All

    // MARK: - WebSocket: AggTrade

    public func connectAggTrade(
        symbol: String,
        onUpdate: @escaping ([String: Any]) -> Void
    ) {
        disconnectAggTrade()
        let url = URL(string: "\(streamBase)/ws/\(symbol.lowercased())@aggTrade")!
        aggTradeTask = session.webSocketTask(with: url)
        aggTradeTask?.resume()
        startPingTimer(for: .aggTrade)
        listenAggTrade(onUpdate: onUpdate)
    }

    private func listenAggTrade(onUpdate: @escaping ([String: Any]) -> Void) {
        aggTradeTask?.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let err):
                if !Self.isBenignWS(err) { print("aggTrade ws receive error:", err) }
            case .success(let message):
                if let data = message.stringData,
                   let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
                {
                    onUpdate(json)
                }
                self.listenAggTrade(onUpdate: onUpdate)
            }
        }
    }

    public func disconnectAggTrade() {
        stopPingTimer(.aggTrade)
        aggTradeTask?.cancel(with: .goingAway, reason: nil)
        aggTradeTask = nil
    }

    public func disconnectAll() {
        disconnectKline()
        disconnectMiniTicker()
        disconnectTicker()
        disconnectAggTrade()
    }

    // MARK: - Helpers

    private enum PingKind { case kline, mini, ticker, aggTrade }

    private func startPingTimer(for kind: PingKind) {
        let timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) {
            [weak self] _ in
            guard let self else { return }
            switch kind {
            case .kline:
                self.klineTask?.sendPing { err in
                    if let err, !Self.isBenignWS(err) { print("kline ping error:", err) }
                }
            case .mini:
                self.miniTickerTask?.sendPing { err in
                    if let err, !Self.isBenignWS(err) { print("miniTicker ping error:", err) }
                }
            case .ticker:
                self.tickerTask?.sendPing { err in
                    if let err, !Self.isBenignWS(err) { print("ticker ping error:", err) }
                }
            case .aggTrade:
                self.aggTradeTask?.sendPing { err in
                    if let err, !Self.isBenignWS(err) { print("aggTrade ping error:", err) }
                }
            }
        }
        switch kind {
        case .kline:    pingTimerKline = timer
        case .mini:     pingTimerMini = timer
        case .ticker:   pingTimerTicker = timer
        case .aggTrade: pingTimerAggTrade = timer
        }
        RunLoop.main.add(timer, forMode: .common)
    }

    private func stopPingTimer(_ kind: PingKind) {
        switch kind {
        case .kline:
            pingTimerKline?.invalidate()
            pingTimerKline = nil
        case .mini:
            pingTimerMini?.invalidate()
            pingTimerMini = nil
        case .ticker:
            pingTimerTicker?.invalidate()
            pingTimerTicker = nil
        case .aggTrade:
            pingTimerAggTrade?.invalidate()
            pingTimerAggTrade = nil
        }
    }

    /// `-999 cancelled`, `POSIX 57 Socket is not connected` gibi doğal kapatma/yeniden bağlanma durumlarını filtrele
    private static func isBenignWS(_ error: Error) -> Bool {
        let nsErr = error as NSError
        if nsErr.domain == NSURLErrorDomain && nsErr.code == -999 {
            return true
        }  // cancelled
        if nsErr.domain == NSPOSIXErrorDomain && nsErr.code == 57 {
            return true
        }  // socket not connected
        if nsErr.domain == NSPOSIXErrorDomain && nsErr.code == 53 {
            return true
        }  //software caused connection abort
        return false
    }

    public func fetchExchangeInfo(
        completion: @escaping (Result<ExchangeInfo, Error>) -> Void
    ) {
        let url = URL(string: "https://api.binance.com/api/v3/exchangeInfo")!
        let task = session.dataTask(with: url) { data, _, err in
            if let err = err {
                completion(.failure(err))
                return
            }
            guard let data = data else {
                completion(.failure(NSError(domain: "no-data", code: 0)))
                return
            }
            do {
                let info = try JSONDecoder().decode(
                    ExchangeInfo.self,
                    from: data
                )
                completion(.success(info))
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }
}

// MARK: - Message helper

extension URLSessionWebSocketTask.Message {
    fileprivate var stringData: Data? {
        switch self {
        case .string(let s): return s.data(using: .utf8)
        case .data(let d): return d
        @unknown default: return nil
        }
    }
}
