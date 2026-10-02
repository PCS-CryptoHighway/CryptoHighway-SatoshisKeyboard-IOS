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
            case "FIRE_MASTER": return "FireMaster"
            case "APS_MASTER": return "APSMaster"
            case "OMEGATSU_MASTER": return "OmegatsuMaster"
            case "ATACK_MASTER": return "AtackMaster"
            case "ULTIMATE_MASTER": return "UltimateMaster"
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
            case "usdMultiplier": return "Virtual $ Multiplier"
            case "apsBonus": return "APS Bonus"
            case "omegatsuMultiplier": return "Omegatsu Multiplier"
            case "fireStackLimit": return "Fire Stack Limit"
            case "comboDamageBonus": return "Combo Damage"
            default: return key
            }
        }
    }
}
