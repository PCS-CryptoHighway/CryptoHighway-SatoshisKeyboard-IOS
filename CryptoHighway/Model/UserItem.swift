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
    let itemCode: String
    let quantity: Int
    let availableQuantity: Int
    let level: Int
    let consumable: Bool
    let name: String
    let description: String
    let imageUrl: String
    let createdAt: String?
    /// Veteran yaldızlama — item takılıyken tamamlanan Omegatsu chain sayısı
    /// (kozmetik; kullanımla kazanılır, satılamaz).
    let masteryCount: Int?
    let gildedAt: String?

    var isGilded: Bool { gildedAt != nil }

    var displayName: String {
        formatItemName(name, level: level)
    }

    var tierInfo: TierDisplayInfo {
        TierDisplayInfo.from(internalLevel: level)
    }
}
