//
//  MarketPlaceOrderData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 28.01.2026.
//

import Foundation

struct MarketPlaceOrderData: Decodable, Identifiable {
    let id: String
    let userId: String
    let tradePairId: String
    let side: String
    let type: String
    let status: String
    let price: String
    let quantity: Int
    let filledQuantity: Int
    let remainingQty: Int
    let createdAt: String
    let filledAt: String?
    let cancelledAt: String?
}
