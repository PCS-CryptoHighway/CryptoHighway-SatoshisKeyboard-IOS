//
//  LFABadge.swift
//  CryptoHighway
//

import Foundation

struct BadgeStatusResponse: Decodable {
    let data: BadgeStatus
}

struct BadgeStatus: Decodable {
    let setComplete: Bool
    let equippedCount: Int
    let setItems: [SetItem]
    let activeBadge: ActiveBadge?

    struct SetItem: Decodable, Identifiable {
        let itemCode: String
        let equipped: Bool

        var id: String { itemCode }

        var displayName: String {
            switch itemCode {
            case "ITM_104": return "ITM-104"
            case "CPS_MASTER": return "CPS Master"
            case "MUGETSU_MASTER": return "Mugetsu Master"
            default: return itemCode
            }
        }
    }

    struct ActiveBadge: Decodable {
        let setId: String?
        let itemCode: String?
        let displayName: String
        let description: String?
        let passives: [BadgePassive]?
    }

    struct BadgePassive: Decodable, Identifiable {
        let key: String
        let value: Double

        var id: String { key }

        var displayLabel: String {
            switch key {
            case "usdMultiplier": return "USD Multiplier"
            case "cpsMaxLimit": return "CPS Max Limit"
            case "mugetsuMultiplier": return "Mugetsu Multiplier"
            case "cpsPerTrigger": return "CPS per Trigger"
            default: return key
            }
        }
    }
}
