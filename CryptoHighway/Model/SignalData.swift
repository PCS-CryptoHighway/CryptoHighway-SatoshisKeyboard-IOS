//
//  SignalData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.11.2025.
//

import Foundation

struct SignalData: Decodable, Identifiable {
    let id: String
    let truePositionLabel: String?
    let warningLabel: String?
    let reasoning: String?
    let currentMarket: String
    let marketTrend: String
    let trendValue: Double
    let mediumTermProbability: String
    let mtpiValue: Double
    let longTermProbability: String
    let ltpiValue: Double
    let description: String
    let executeAllowed: Bool?
    let executeCount: Int?
    let reactionCount: Int?
    let createdAt: String
    let updatedAt: String
    let assets: [SignalAsset]

    struct SignalAsset: Decodable, Identifiable {
        let id: String
        let symbol: String
        let percentage: Double
        let missionId: String
    }
}
