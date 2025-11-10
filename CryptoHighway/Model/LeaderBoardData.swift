//
//  LeaderBoardData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.11.2025.
//

import Foundation

struct LeaderBoardData: Codable, Identifiable {
    let id: String
    let leaderboardId: String
    let userId: String
    let period: String
    let periodTimestamp: String
    let score: String
    let avg_numerator: String?
    let avg_denominator: String?
    let updatedAt: String
}
