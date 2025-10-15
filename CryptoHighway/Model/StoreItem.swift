//
//  StoreItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 24.09.2025.
//

import Foundation

struct StoreItem: Decodable, Identifiable, Equatable{
    let id: String
    let userItemId: String?
    let sellerId: String?
    let currency: String
    let price: String
    let quantity: Int
    let createdAt: String?
    let soldAt: String?
    let status: String?
    let itemId: String
    let name: String
    let description: String
    let imageUrl: String
    let note: String?
}
