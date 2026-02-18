//
//  TradeHistoryData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.02.2026.
//

import Foundation
 
struct TradeHistoryData: Decodable {
    let id: String
    let price: String
    let quantity: Int
    let totalAmount: String
    let executedAt: String
    let baseItemName: String
    let baseItemImageUrl: String
    let quoteItemName: String
    let quoteItemImageUrl: String
    let role: String
}

extension TradeHistoryData {
    var dateObject: Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: self.executedAt)
    }
}

struct HistoryDetailParams: Hashable {
    let baseName: String
    let baseImage: String
    let quoteName: String
    let quoteImage: String
    let totalAmount: String
    let price: String
    let quantity: String
    let date: String
}
