//
//  SymbolSearchViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.11.2025.
//

import Combine
import Foundation

@MainActor
final class SymbolSearchViewModel: ObservableObject {
    @Published private(set) var allSymbols: [ExchangeInfo.SymbolInfo] = []
    @Published var results: [ExchangeInfo.SymbolInfo] = []
    private let service = BinanceService()
    private var loaded = false

    func loadIfNeeded() {
        guard !loaded else { return }
        service.fetchExchangeInfo { [weak self] res in
            Task { @MainActor in
                switch res {
                case .success(let info):
                    self?.allSymbols = info.symbols.filter {
                        $0.status == "TRADING" &&  $0.quoteAsset == "USDT"
                    }
                    self?.loaded = true
                case .failure:
                    break
                }
            }
        }
    }

    func search(_ q: String) {
        let query = q.uppercased().trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else {
            results = []
            return
        }
        results = allSymbols.filter { s in
            s.symbol.contains(query) || s.baseAsset.contains(query)
                || s.quoteAsset.contains(query)
        }
        // istersen burada sonuçları ilk 50 ile sınırla
        if results.count > 50 { results = Array(results.prefix(50)) }
    }
}
