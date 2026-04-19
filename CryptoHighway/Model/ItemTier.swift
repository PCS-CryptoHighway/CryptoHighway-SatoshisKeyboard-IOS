//
//  ItemTier.swift
//  CryptoHighway
//

import SwiftUI

// MARK: - Tier Constants

struct TierConstants {
    static let standardMax = 10       // 0-9 = Standard
    static let paragonMax  = 1010     // 10-1009 = Paragon
    static let ancientMax  = 11010    // 1010-11009 = Ancient
    // 11010 = Primal Ancient (single level, no sub-levels)
}

// MARK: - Item Tier

enum ItemTier: String, Codable {
    case standard = "STANDARD"
    case paragon = "PARAGON"
    case ancient = "ANCIENT"
    case primalAncient = "PRIMAL_ANCIENT"
}

// MARK: - Tier Display Info

struct TierDisplayInfo {
    let tier: ItemTier
    let prefix: String
    let displayLevel: Int?
    let color: Color
    let glowColor: Color
    let borderWidth: CGFloat

    var isPrimalAncient: Bool { tier == .primalAncient }

    static func from(internalLevel: Int) -> TierDisplayInfo {
        let level = max(0, internalLevel)

        if level < TierConstants.standardMax {
            return TierDisplayInfo(
                tier: .standard,
                prefix: "",
                displayLevel: level == 0 ? nil : level,
                color: .white,
                glowColor: .clear,
                borderWidth: 2
            )
        } else if level < TierConstants.paragonMax {
            let dl = level - TierConstants.standardMax
            return TierDisplayInfo(
                tier: .paragon,
                prefix: "Paragon",
                displayLevel: dl == 0 ? nil : dl,
                color: Color(hex: "3B82F6"),
                glowColor: Color(hex: "3B82F6").opacity(0.4),
                borderWidth: 3
            )
        } else if level < TierConstants.ancientMax {
            let dl = level - TierConstants.paragonMax
            return TierDisplayInfo(
                tier: .ancient,
                prefix: "Ancient",
                displayLevel: dl == 0 ? nil : dl,
                color: Color(hex: "F97316"),
                glowColor: Color(hex: "F97316").opacity(0.5),
                borderWidth: 3
            )
        } else {
            return TierDisplayInfo(
                tier: .primalAncient,
                prefix: "Primal Ancient",
                displayLevel: nil,
                color: Color(hex: "EF4444"),
                glowColor: Color(hex: "EF4444").opacity(0.6),
                borderWidth: 4
            )
        }
    }
}

// MARK: - Tier Name Colors

extension ItemTier {
    var nameColor: Color {
        switch self {
        case .standard:      return .white
        case .paragon:       return Color(hex: "60A5FA")
        case .ancient:       return Color(hex: "FB923C")
        case .primalAncient: return Color(hex: "F87171")
        }
    }

    var frameBorderColor: Color {
        switch self {
        case .standard:      return Color(hex: "6B7280")
        case .paragon:       return Color(hex: "3B82F6")
        case .ancient:       return Color(hex: "F97316")
        case .primalAncient: return Color(hex: "EF4444")
        }
    }

    var backgroundColor: Color {
        switch self {
        case .standard:      return Color(hex: "1F2937")
        case .paragon:       return Color(hex: "1E3A5F")
        case .ancient:       return Color(hex: "3D1F00")
        case .primalAncient: return Color(hex: "3B0000")
        }
    }
}

// MARK: - Item Name Formatting

func formatItemName(_ name: String, level: Int) -> String {
    let info = TierDisplayInfo.from(internalLevel: level)
    var parts: [String] = []
    if !info.prefix.isEmpty { parts.append(info.prefix) }
    if let dl = info.displayLevel { parts.append("+\(dl)") }
    parts.append(name)
    return parts.joined(separator: " ")
}
