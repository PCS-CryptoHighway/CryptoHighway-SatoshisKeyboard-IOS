//
//  LFAEquipment.swift
//  CryptoHighway
//

import Foundation

// MARK: - Equipped Items Response
struct EquippedItemsResponse: Decodable {
    let data: [EquippedGameItem]
}

struct EquippedGameItem: Decodable, Identifiable, Equatable {
    let id: String
    let name: String
    let imageUrl: String
    let itemCode: String
    let equippedSlot: Int
    let availableQuantity: Int
    let level: Int?
}

// MARK: - Available Game Items Response
struct GameItemsResponse: Decodable {
    let data: [UserGameItem]
}

struct UserGameItem: Decodable, Identifiable {
    let id: String
    let name: String
    let imageUrl: String
    let itemCode: String
    let availableQuantity: Int
    let level: Int?
}

// MARK: - Equip Request / Response
struct EquipItemRequest: Encodable {
    let userItemId: String
    let gameSlug: String
    let slot: Int
}

struct EquipItemResponse: Decodable {
    let data: EquippedGameItem
}

// MARK: - Item Stat Blueprints
enum ItemBlueprint: String, CaseIterable {
    case ultimateMaster = "ULTIMATE_MASTER"
    case cpsMaster = "CPS_MASTER"
    case mugetsuMaster = "MUGETSU_MASTER"
    case itm104 = "ITM_104"

    var statName: String {
        switch self {
        case .ultimateMaster: return "USD Multiplier"
        case .cpsMaster: return "CPS Max Limit"
        case .mugetsuMaster: return "Mugetsu Multiplier"
        case .itm104: return "CPS per Trigger"
        }
    }

    var base: Double {
        switch self {
        case .ultimateMaster: return 20
        case .cpsMaster: return 5
        case .mugetsuMaster: return 2
        case .itm104: return 1
        }
    }

    var standardScaling: Double {
        switch self {
        case .ultimateMaster: return 5
        case .cpsMaster: return 2
        case .mugetsuMaster: return 0.8
        case .itm104: return 0.5
        }
    }

    var paragonScaling: Double {
        switch self {
        case .ultimateMaster: return 1
        case .cpsMaster: return 1
        case .mugetsuMaster: return 0.5
        case .itm104: return 0.2
        }
    }

    /// Final = Base + (min(level, 10) × standardScaling) + (max(0, level - 10) × paragonScaling)
    func computeStat(level: Int) -> Double {
        let lvl = max(0, level)
        let standard = Double(min(lvl, 10)) * standardScaling
        let paragon = Double(max(0, lvl - 10)) * paragonScaling
        return base + standard + paragon
    }

    static func from(itemCode: String) -> ItemBlueprint? {
        allCases.first { $0.rawValue == itemCode }
    }
}
