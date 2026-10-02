//
//  RefinementModels.swift
//  CryptoHighway
//
//  Quantum Forge (Refinement) data models
//

import Foundation

// MARK: - Preview Response (backend wraps in "data")

struct RefinementPreviewWrapper: Decodable {
    let data: RefinementPreviewResponse
}

struct RefinementPreviewResponse: Decodable {
    let currentLevel: Int
    let nextLevel: Int
    let currentTier: String
    let nextTier: String
    let currentDisplayLevel: Int
    let nextDisplayLevel: Int
    let baseChance: Double
    let p1xCost: Double
    let goldCost: Int
    let requiresSacrifice: Bool
    let copyScrollAllowed: Bool
    let refineFireRequired: Int
    let minSacrificeLevel: Int
    let minSacrificeTier: String

    var currentItemTier: ItemTier {
        ItemTier(rawValue: currentTier) ?? .standard
    }

    var nextItemTier: ItemTier {
        ItemTier(rawValue: nextTier) ?? .standard
    }

    var isTierUpgrade: Bool {
        currentTier != nextTier
    }

    /// SAYI POLİTİKASI §7b.2 FACT-4 — ÖDENECEK MALİYET. Asla kısaltılmaz.
    /// Eski hâl `$%.0fM` half-up ile 1.499.999 P1X'lik maliyeti "$1M",
    /// 1.500.000'lik maliyeti "$2M" gösteriyordu; oyuncu Quantum Forge'da
    /// ne ödeyeceğini yanlış biliyordu. Artık tam, gruplu.
    /// dalga-8 (h.34 + KARAR 52): P1X maliyeti oyuncuya sanal $ olarak
    /// görünür (÷100, `$12,345.00` / `$12.345,00`); P1X adı/X⃒ işareti yok.
    var formattedP1xCost: String {
        P1XSymbol.dolar(p1xCost, dil: AppLocale.paraDili)
    }

    var formattedGoldCost: String {
        "\(goldCost) GOLD"
    }
}

// MARK: - Refine Request

struct RefinementRequest: Encodable {
    let userItemId: String
    let sacrificeUserItemId: String?
    let useCopyScroll: Bool
    let boostItemCount: Int
}

// MARK: - Refine Response (backend wraps in "data")

struct RefinementResultWrapper: Decodable {
    let data: RefinementResultResponse
}

struct RefinementResultResponse: Decodable, Equatable {
    static func == (lhs: RefinementResultResponse, rhs: RefinementResultResponse) -> Bool {
        lhs.success == rhs.success && lhs.newLevel == rhs.newLevel && lhs.effectiveChance == rhs.effectiveChance
    }

    let success: Bool
    let newLevel: Int
    let tier: String
    let displayLevel: Int
    let costPaid: RefinementCost
    let message: String
    let boostItemsUsed: Int
    let effectiveChance: Double
    let equalLevelBonus: Bool

    var newItemTier: ItemTier {
        ItemTier(rawValue: tier) ?? .standard
    }
}

struct RefinementCost: Decodable {
    let p1xAmount: Double
    let goldAmount: Int
}

// MARK: - Refinable Items Response

struct RefinableItemsResponse: Decodable {
    let data: [UserItem]
}

// MARK: - Sacrifice Candidates Response

struct SacrificeCandidatesResponse: Decodable {
    let data: [UserItem]
}

// MARK: - Scroll Inventory (backend wraps in "data")

struct ScrollInventoryWrapper: Decodable {
    let data: ScrollInventoryResponse
}

struct ScrollInventoryResponse: Decodable {
    let copyScrolls: Int
    let boostScrolls: Int
}

// MARK: - RefineMaster Check

struct RefineFireCheckResponse: Decodable {
    let hasRefineMaster: Bool
    let refineMasterLevel: Int
    let requiredLevel: Int
    let sufficient: Bool
}
