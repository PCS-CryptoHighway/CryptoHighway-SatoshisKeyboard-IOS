//
//  Order.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 28.10.2025.
//

import Foundation

struct Order: Decodable, Identifiable{
    let id: String
    let userId: String
    let symbol: String
    /// DONMUŞ tel kelimesi — bkz. SideFormatter.swift.
    let side: String
    /// ADDITIVE doğru yön; eski backend göndermez (nil → `side` fallback'i).
    let direction: String?
    let type: String
    let status: String
    let price: String?
    let marginUsd: String
    let sizeUsd: String
    let fee: Int?
    let leverage: Int?
    let createdAt: String
    let triggeredAt: String?
    let cancelledAt: String?
    let filledPrice: String?
    let stopLossPrice: String?
    let takeProfitPrice: String?
    let mode: String?
}

