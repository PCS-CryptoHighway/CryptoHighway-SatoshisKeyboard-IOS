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

    @Published var topCoins: [ExchangeInfo.SymbolInfo] = []
    @Published var isLoadingTopCoins: Bool = false

    private let service = BinanceService()
    private var loaded = false

    func loadIfNeeded() {
        guard !loaded else { return }
        service.fetchExchangeInfo { [weak self] res in
            Task { @MainActor in
                switch res {
                case .success(let info):
                    self?.allSymbols = info.symbols.filter {
                        $0.status == "TRADING" && $0.quoteAsset == "USDT"
                    }
                    self?.loaded = true
                    self?.fetchTopCoins()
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

    // YENİ: Hacmi en yüksek coinleri çeken fonksiyon
    private func fetchTopCoins() {
        isLoadingTopCoins = true

        service.fetchAll24hTickers { [weak self] res in
            Task { @MainActor in
                self?.isLoadingTopCoins = false

                switch res {
                case .success(let tickers):
                    // a. Sadece USDT paritelerini filtrele
                    // b. QuoteVolume'a (İşlem Hacmi) göre sırala (Büyükten küçüğe)
                    // c. İlk 50 tanesini al
                    let sortedTickers =
                        tickers
                        .filter { $0.symbol.hasSuffix("USDT") }
                        .sorted {
                            (Double($0.quoteVolume) ?? 0)
                                > (Double($1.quoteVolume) ?? 0)
                        }
                        .prefix(50)
                    
                    PriceStore.shared.updateWithTickers(Array(sortedTickers))

                    // d. Bu ticker'ların SymbolInfo objelerini allSymbols içinden bul
                    // Çünkü UI tarafı SymbolInfo objesi bekliyor
                    var tempTopCoins: [ExchangeInfo.SymbolInfo] = []

                    for ticker in sortedTickers {
                        // Ticker sembolü ile allSymbols içindeki sembolü eşleştir
                        if let foundSymbol = self?.allSymbols.first(where: {
                            $0.symbol == ticker.symbol
                        }) {
                            tempTopCoins.append(foundSymbol)
                        }
                    }

                    self?.topCoins = tempTopCoins

                case .failure(let error):
                    print("Top coins fetch error: \(error)")
                }
            }
        }
    }
}
