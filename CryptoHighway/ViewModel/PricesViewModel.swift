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
    @Published private(set) var changePct: [String: Double] = [:]

    private let service: BinanceService
    private var isStarted = false
    private var tracked: Set<String> = []

    init(service: BinanceService = BinanceService()) { self.service = service }

    func startTracking(symbols: Set<String>) {
        let syms = symbols.map { $0.uppercased() }
        let newSet = Set(syms)
        guard !newSet.isEmpty else { return }

        let previouslyTracked = tracked
        tracked.formUnion(newSet)

        if !isStarted {
            isStarted = true
            service.disconnectMiniTicker()

            service.connectMiniTicker { [weak self] event in
                Task { @MainActor in
                    guard let self, self.isStarted else { return }
                    guard
                        let sym = (event["s"] as? String)?.uppercased(),
                        self.tracked.contains(sym)
                    else { return }

                    if let cStr = event["c"] as? String,
                        let price = Double(cStr)
                    {
                        self.last[sym] = price
                    }
                    if let pStr = event["P"] as? String, let pct = Double(pStr)
                    {
                        self.changePct[sym] = pct
                    }
                }
            }
        }

        let actuallyNew = newSet.subtracting(previouslyTracked)
        actuallyNew.forEach { sym in
            service.fetch24hTicker(symbol: sym) { [weak self] res in
                Task { @MainActor in
                    guard let self else { return }
                    if case .success(let t) = res {
                        if let p = Double(t.lastPrice) {
                            self.last[sym] = p
                        }
                        if let pct = Double(t.priceChangePercent) {
                            self.changePct[sym] = pct
                        }
                    }
                }
            }
        }
    }
    
    func stopTracking(symbols: Set<String>){
        let syms = symbols.map { $0.uppercased() }
        let set = Set(syms)
        tracked.subtract(set)
        
        set.forEach { sym in
            last.removeValue(forKey: sym)
            changePct.removeValue(forKey: sym)
        }
    }

    func stop() {
        isStarted = false
        tracked.removeAll()
        service.disconnectMiniTicker()
        last.removeAll()
        changePct.removeAll()
    }

    func price(of symbol: String) -> Double? {
        last[symbol.uppercased()]
    }
    func changePercent(of symbol: String) -> Double? {
        changePct[symbol.uppercased()]
    }
}
