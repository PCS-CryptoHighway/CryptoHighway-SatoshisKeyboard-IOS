//
//  BuyAnItemData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.01.2026.
//

import Foundation

struct BuyAnItemData: Decodable, Identifiable {
    let id: String
    let userId: String
    let tradePairId: String
    let side: String
    let type: String
    let status: String
    let price: Int?
    let quantity: Int
    let filledQuantity: Int
    let remainingQty: Int
    let createdAt: String?
    let filledAt: String?
    let cancelledAt: String?
}
