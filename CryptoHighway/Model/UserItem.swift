//
//  UserItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.10.2025.
//

import Foundation

struct UserItem: Codable, Identifiable {
    let id: String
    let userId: String
    let itemId: String
    let quantity: Int
    let availableQuantity: Int
    let name: String
    let description: String
    let imageUrl: String
    let createdAt: String?
}
