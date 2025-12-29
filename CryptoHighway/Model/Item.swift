//
//  Item.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 29.12.2025.
//

import Foundation

struct Item: Decodable, Identifiable {
    let id: String
    let parentId: String?
    let name: String
    let imageUrl: String
    let itemCode: String
    let consumable: Bool
    let description: String
    let createdAt: String
    let updatedAt: String
    let status: String
    let category: String?
    let game: String?
}
