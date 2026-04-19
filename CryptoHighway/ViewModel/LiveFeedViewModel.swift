//
//  LiveFeedViewModel.swift
//  CryptoHighway
//
//  Live trade feed — backend proxy üzerinden (Dumb Client)
//

import Foundation

struct AggTrade: Identifiable {
    let id: Int64
    let price: Double
    let qty: Double
    let quoteQty: Double
    let time: TimeInterval
    let isBuy: Bool
}

@MainActor
final class LiveFeedViewModel: ObservableObject {
    @Published var trades: [AggTrade] = []

    func start(symbol: String) {
        // Trade feed backend'den gelecek — şimdilik boş
    }

    func stop() {
        // Temizlik gerekmez
    }
}
