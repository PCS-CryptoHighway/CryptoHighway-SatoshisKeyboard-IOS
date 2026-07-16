//
//  PairData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.01.2026.
//

import Foundation

struct PairData: Decodable, Identifiable, Equatable {
    let id: String
    let baseItemId: String
    let baseItemName: String
    let baseItemImageUrl: String
    /// Backend 2026-07-16'dan beri döner — ItemIcon yerel pixel-art eşlemesi.
    let baseItemCode: String?
    let quoteAsset: String
    let quoteItemId: String?
    let quoteItemName: String?
    let quoteItemImageUrl: String?
    let quoteItemCode: String?
    let status: String
    let minQuantity: Int
    let lastPrice: String?
    let volume24h: String
    let priceChange24h: String
    let high24h: String?
    let low24h: String?
}
