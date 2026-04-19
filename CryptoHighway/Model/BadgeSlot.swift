//
//  BadgeSlot.swift
//  CryptoHighway
//
//  V3 Badge Slot model — Rozet Sinerjisi
//

import Foundation

struct AllBadgeSlotsResponse: Decodable {
    let data: [BadgeSlot]
}

struct SingleBadgeSlotResponse: Decodable {
    let data: BadgeSlot
}

struct BadgeSlot: Decodable, Identifiable {
    var id: Int { slot }

    let slot: Int
    let gameSlug: String
    let setComplete: Bool
    let paragon: Int
    let frameLevel: Int
    let equippedItems: [BadgeEquippedItem]
    let availablePassives: [String]
    let selectedPassive: String?
    let passives: [String: Double]?
}

struct BadgeEquippedItem: Decodable, Identifiable {
    var id: String { itemCode }
    let itemCode: String
    let level: Int
    let name: String
    let imageUrl: String?
}

extension BadgeSlot {
    var frameColor: String {
        switch frameLevel {
        case 5: return "FF0000"
        case 4: return "FF4500"
        case 3: return "FFD700"
        case 2: return "8B5CF6"
        case 1: return "2DD4A8"
        default: return "808080"
        }
    }
}
