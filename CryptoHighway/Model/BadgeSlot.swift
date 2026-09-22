//
//  BadgeSlot.swift
//  CryptoHighway
//
//  V3 Badge Slot model — Rozet Sinerjisi
//

import Foundation
import SwiftUI  // 13.2 hex göçü: `Color.<token>Hex` sabitleri için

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
        case 4: return Color.dropAncientKorHex
        case 3: return Color.brandGoldHex
        case 2: return Color.brandPurpleHex
        case 1: return Color.brandCyanHex
        default: return Color.dropBasicGriHex
        }
    }
}
