//
//  SymbolSearchViewModel.swift
//  CryptoHighway
//
//  Symbol search — backend proxy üzerinden (Dumb Client)
//

import Combine
import Foundation

@MainActor
final class SymbolSearchViewModel: ObservableObject {
    @Published private(set) var allSymbols: [ExchangeInfo.SymbolInfo] = []
    @Published var results: [ExchangeInfo.SymbolInfo] = []

    @Published var topCoins: [ExchangeInfo.SymbolInfo] = []
    @Published var isLoadingTopCoins: Bool = false

    private var cancellables = Set<AnyCancellable>()
    private var loaded = false

    // Desteklenen semboller (backend'deki SYMBOL_TO_COINGECKO ile uyumlu)
    private let supportedSymbols = ["BTCUSDT", "ETHUSDT", "BNBUSDT", "SOLUSDT"]

    func loadIfNeeded() {
        guard !loaded else { return }
        loaded = true

        // Backend'den dinamik liste almak yerine sabit desteklenen semboller
        allSymbols = supportedSymbols.map { sym in
            ExchangeInfo.SymbolInfo(
                symbol: sym,
                status: "TRADING",
                baseAsset: String(sym.dropLast(4)),
                quoteAsset: "USDT"
            )
        }
        results = allSymbols
    }

    func search(_ query: String) {
        if query.isEmpty {
            results = allSymbols
        } else {
            results = allSymbols.filter {
                $0.symbol.localizedCaseInsensitiveContains(query) ||
                $0.baseAsset.localizedCaseInsensitiveContains(query)
            }
        }
    }

    func loadTopCoins() {
        isLoadingTopCoins = true
        topCoins = allSymbols
        isLoadingTopCoins = false
    }
}
