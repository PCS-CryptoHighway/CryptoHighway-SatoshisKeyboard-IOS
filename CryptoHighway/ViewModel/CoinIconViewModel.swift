//
//  CoinIconViewModel.swift
//  CryptoHighway
//

import Foundation

@MainActor
final class CoinIconViewModel: ObservableObject {
    @Published private(set) var iconURL: URL?

    func load(symbol: String) {
        iconURL = CoinIconService.url(for: symbol)
    }
}
