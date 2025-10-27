// BinanceService.swift
import Foundation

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
    public var day: Date {
        Date(timeIntervalSince1970: openTime)
    }
}

public struct Ticker24h: Decodable {
    public let lastPrice: String
    public let priceChange: String
    public let priceChangePercent: String
    public let openPrice: String
    public let highPrice: String
    public let lowPrice: String
    public let volume: String
    public let quoteVolume: String
}

public class BinanceService {
    private let restBase = "https://api.binance.com"
    private var webSocketTask: URLSessionWebSocketTask?
    private var session = URLSession(configuration: .default)
    
    public init() {}
    
    // REST fetch klines
    public func fetchKlines(symbol: String = "BTCUSDT", interval: String = "1m", limit: Int = 500, startTime: Int64? = nil, endTime: Int64? = nil, completion: @escaping (Result<[Candle], Error>) -> Void) {
        var comps = URLComponents(string: "\(restBase)/api/v3/klines")!
        var queryItems = [URLQueryItem(name: "symbol", value: symbol), URLQueryItem(name: "interval", value: interval), URLQueryItem(name: "limit", value: "\(limit)")]
        if let s = startTime { queryItems.append(URLQueryItem(name: "startTime", value: "\(s)")) }
        if let e = endTime { queryItems.append(URLQueryItem(name: "endTime", value: "\(e)")) }
        comps.queryItems = queryItems
        
        let req = URLRequest(url: comps.url!)
        let task = session.dataTask(with: req) { data, resp, err in
            if let err = err { completion(.failure(err)); return }
            guard let data = data else { completion(.failure(NSError(domain:"no-data", code:0))); return }
            do {
                if let arr = try JSONSerialization.jsonObject(with: data) as? [[Any]] {
                    // BinanceService.fetchKlines(...) içindeki compactMap'i şöyle yaz:
                    let candles = arr.compactMap { item -> Candle? in
                        // Binance kline: [0..11] en az 12 alan
                        guard item.count >= 12,
                              let openTimeMs = (item[0] as? NSNumber)?.doubleValue ?? item[0] as? Double,
                              let openStr    = item[1] as? String,
                              let highStr    = item[2] as? String,
                              let lowStr     = item[3] as? String,
                              let closeStr   = item[4] as? String,
                              let volStr     = item[5] as? String,
                              let closeTimeMs = (item[6] as? NSNumber)?.doubleValue ?? item[6] as? Double,
                              let qVolStr     = item[7] as? String
                        else { return nil }
                        
                        return Candle(
                            openTime:  openTimeMs / 1000.0,
                            open:      Double(openStr)  ?? 0,
                            high:      Double(highStr)  ?? 0,
                            low:       Double(lowStr)   ?? 0,
                            close:     Double(closeStr) ?? 0,
                            volume:    Double(volStr)   ?? 0,
                            quoteVolume: Double(qVolStr) ?? 0,
                            closeTime: closeTimeMs / 1000.0
                        )
                    }
                    completion(.success(candles))
                } else {
                    completion(.failure(NSError(domain:"parse-error", code:0)))
                }
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }
    
    // WebSocket for single symbol kline
    public func connectKline(symbol: String = "BTCUSDT", interval: String = "1m", onUpdate: @escaping ([String:Any]) -> Void) {
        disconnect()
        let stream = "\(symbol.lowercased())@kline_\(interval)"
        let urlString = "wss://stream.binance.com:9443/ws/\(stream)"
        guard let url = URL(string: urlString) else { return }
        webSocketTask = session.webSocketTask(with: url)
        webSocketTask?.resume()
        listen(onUpdate: onUpdate)
    }
    
    private func listen(onUpdate: @escaping ([String:Any]) -> Void) {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .failure(let err):
                print("ws receive error:", err)
                // reconnect/backoff logic here if desired
            case .success(let message):
                switch message {
                case .string(let text):
                    if let data = text.data(using: .utf8) {
                        if let json = try? JSONSerialization.jsonObject(with: data) as? [String:Any] {
                            onUpdate(json)
                        }
                    }
                case .data(let d):
                    if let json = try? JSONSerialization.jsonObject(with: d) as? [String:Any] {
                        onUpdate(json)
                    }
                @unknown default:
                    break
                }
                // continue listening
                self?.listen(onUpdate: onUpdate)
            }
        }
    }
    
    public func disconnect() {
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
    }
}

extension BinanceService {
    public func fetch24hTicker(symbol: String,
                               completion: @escaping (Result<Ticker24h, Error>) -> Void) {
        let url = URL(string: "\(restBase)/api/v3/ticker/24hr?symbol=\(symbol)")!
        let task = session.dataTask(with: url) { data, _, err in
            if let err = err { completion(.failure(err)); return }
            guard let data = data else { completion(.failure(NSError(domain:"no-data", code:0))); return }
            do {
                let ticker = try JSONDecoder().decode(Ticker24h.self, from: data)
                completion(.success(ticker))
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }
}
