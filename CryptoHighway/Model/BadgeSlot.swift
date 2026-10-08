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
    /// KARAR 67 (Server `sk-u1u5-ekonomi`): pasifin ÇALIŞTIĞI seviye — sahip
    /// olunan en yüksek kopyanın seviyesi (paragon DEĞİL). Kopya yoksa `nil`.
    /// Eski sunucu alanı göndermez → `nil` (çözüm düşmez).
    let passiveLevel: Int?
    /// `ACTIVE` | `DORMANT`. Pasif seçili değilse `nil`.
    let passiveState: String?
}

extension BadgeSlot {
    /// Seçili pasif uyuyor mu (KARAR 67 c): eşya envanterde yok → etki 0,
    /// seçim silinmez, eşya edinilince kendiliğinden uyanır.
    var pasifUyuyor: Bool {
        selectedPassive != nil && passiveState == LFAPasifDurumu.uyuyor
    }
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
