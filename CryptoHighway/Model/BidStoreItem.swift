//
//  BidStoreItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 24.09.2025.
//

import Foundation

struct BidStoreItem: Decodable, Identifiable {
    let id: String
    let storeItemId: String
    let bidderId: String?
    let bidderUsername: String?
    let bidderAvatarUrl: String?
    let storeItemName: String
    let storeItemDescription: String
    let storeItemImageUrl: String
    let storeItemPrice: String
    let storeItemCurrency: String
    let bid: String
    let currency: String
    let createdAt: String
    let status: String
}

struct UserStoreBids: Decodable, Identifiable {
    let id: String
    let storeItemId: String
    let storeItemName: String
    let storeItemDescription: String
    let storeItemImageUrl: String
    let storeItemPrice: String
    let storeItemCurrency: String
    let bid: String
    let currency: String
    let createdAt: String
    let status: String
}
