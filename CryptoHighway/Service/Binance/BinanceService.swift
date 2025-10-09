// BinanceService.swift
import Foundation

public struct Candle {
    public let openTime: TimeInterval
    public let open: Double
    public let high: Double
    public let low: Double
    public let close: Double
    public let volume: Double
    public let closeTime: TimeInterval
}

public class BinanceService {
    private let restBase = "https://api.binance.com"
    private var webSocketTask: URLSessionWebSocketTask?
    private var session = URLSession(configuration: .default)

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
                    let candles = arr.compactMap { item -> Candle? in
                        guard item.count >= 6,
                              let openTime = item[0] as? TimeInterval,
                              let openStr = item[1] as? String,
                              let highStr = item[2] as? String,
                              let lowStr = item[3] as? String,
                              let closeStr = item[4] as? String,
                              let volStr = item[5] as? String,
                              let closeTime = item[6] as? TimeInterval else { return nil }
                        return Candle(openTime: openTime/1000.0, open: Double(openStr) ?? 0, high: Double(highStr) ?? 0, low: Double(lowStr) ?? 0, close: Double(closeStr) ?? 0, volume: Double(volStr) ?? 0, closeTime: closeTime/1000.0)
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
