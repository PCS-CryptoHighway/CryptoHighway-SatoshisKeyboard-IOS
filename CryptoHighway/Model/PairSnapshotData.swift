//
//  PairSnapshotData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.01.2026.
//

import Foundation

struct PairSnapshotData: Decodable {
    let tradePairId: String
    let baseItemName: String
    let quoteAsset: String
    let lastPrice: String?
    let volume24h: String?
    let priceChange24h: String?
    let high24h: String?
    let low24h: String?
    let bestBid: String?
    let bestAsk: String?
    let bids: [PairSnapshotBids]?
    let asks: [PairSnapshotBids]?
    let availableForSale: Int
    let availableForBuy: Int
}
struct PairSnapshotBids: Decodable {
    let price: String
    let quantity: Int
    let orderCount: Int
}
