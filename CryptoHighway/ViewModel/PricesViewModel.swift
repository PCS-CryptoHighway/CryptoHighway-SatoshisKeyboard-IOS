//
//  PricesViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 30.10.2025.
//

import Foundation

@MainActor
final class PricesViewModel: ObservableObject {
    @Published private(set) var last: [String: Double] = [:]
    private let service: BinanceService
    private var isStarted = false

    init(service: BinanceService = BinanceService()) { self.service = service }

    func startTracking(symbols: Set<String>) {
        guard !symbols.isEmpty else { return }
        service.disconnectMiniTicker()
        isStarted = true
        // !miniTicker@arr ile tüm semboller akabilir; service tarafında filtrele
        service.connectMiniTicker { [weak self] event in
            Task { @MainActor in
                guard let self, self.isStarted else { return }
                // event: { s: "BTCUSDT", c: "118200.40", ... }
                guard
                    let sym = event["s"] as? String,
                    let cStr = event["c"] as? String,
                    let price = Double(cStr),
                    symbols.contains(sym)
                else { return }
                self.last[sym] = price
            }
        }
        // İsteğe bağlı: ilk değerler için 24h ticker REST ile seed
        symbols.forEach { sym in
            service.fetch24hTicker(symbol: sym) { [weak self] res in
                Task { @MainActor in
                    if case .success(let t) = res, let p = Double(t.lastPrice) {
                        self?.last[sym] = p
                    }
                }
            }
        }
    }

    func stop() {
        isStarted = false
        service.disconnectMiniTicker()
        last.removeAll()
    }

    func price(of symbol: String) -> Double? { last[symbol] }
}
