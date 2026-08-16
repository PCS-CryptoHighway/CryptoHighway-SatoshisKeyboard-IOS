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
                color: Color.tierParagon,
                glowColor: Color.tierParagon.opacity(0.4),
                borderWidth: 3
            )
        } else if level < TierConstants.ancientMax {
            let dl = level - TierConstants.paragonMax
            return TierDisplayInfo(
                tier: .ancient,
                prefix: "Ancient",
                displayLevel: dl == 0 ? nil : dl,
                color: Color.tierAncient,
                glowColor: Color.tierAncient.opacity(0.5),
                borderWidth: 3
            )
        } else {
            return TierDisplayInfo(
                tier: .primalAncient,
                prefix: "Primal Ancient",
                displayLevel: nil,
                color: Color.brandRed,
                glowColor: Color.brandRed.opacity(0.6),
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
        case .paragon:       return Color.brandBlue
        case .ancient:       return Color(hex: "FB923C")
        case .primalAncient: return Color(hex: "F87171")
        }
    }

    var frameBorderColor: Color {
        switch self {
        case .standard:      return Color(hex: "6B7280")
        case .paragon:       return Color.tierParagon
        case .ancient:       return Color.tierAncient
        case .primalAncient: return Color.brandRed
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

// MARK: - Stage Tag (Vitrin-1 — RDL monospaced künye)

extension TierDisplayInfo {
    /// RDL monospaced künye: "PARAGON +3" / "ANCIENT +12" / "PRIMAL ANCIENT · MAX".
    /// Standard'da boş string — Standard sahnede sessizdir (künye takmaz).
    /// Tek kaynak: satır mikro-etiketi + vitrin banner'ı buradan okur.
    var stageTag: String {
        // i18n:[K] — TIER ADI (F3.1). "MAX" merdivenin tepesi, çevrilmez.
            if isPrimalAncient { return "PRIMAL ANCIENT · MAX" }
        guard !prefix.isEmpty else { return "" }
        var tag = prefix.uppercased()
        if let dl = displayLevel { tag += " +\(dl)" }
        return tag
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
