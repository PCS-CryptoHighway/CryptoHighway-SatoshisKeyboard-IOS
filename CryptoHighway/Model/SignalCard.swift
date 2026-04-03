//
//  SignalCard.swift
//  CryptoHighway
//

import Foundation

struct SignalCardsResponse: Decodable {
    let data: [SignalCard]
    let cursor: String?
    let limit: Int?
}

struct SignalCard: Decodable, Identifiable {
    let id: String
    let status: String              // OPEN, CLOSED
    let entryAt: String?
    let exitAt: String?
    let officialEntryAt: String?
    let officialExitAt: String?
    let officialPnlPercent: String?
    let playerPnlPercent: String?
    let cycleId: String?
    let assets: [CardAsset]

    struct CardAsset: Decodable, Identifiable {
        let symbol: String
        let percentage: Double

        var id: String { symbol }
    }

    // Helpers
    var isOpen: Bool { status == "OPEN" }

    var assetsSummary: String {
        assets.map { "\($0.symbol) \(Int($0.percentage))%" }.joined(separator: " · ")
    }

    var officialPnlDouble: Double? {
        guard let s = officialPnlPercent else { return nil }
        return Double(s)
    }

    var playerPnlDouble: Double? {
        guard let s = playerPnlPercent else { return nil }
        return Double(s)
    }
}
