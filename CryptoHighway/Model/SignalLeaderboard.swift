//
//  SignalLeaderboard.swift
//  CryptoHighway
//

import Foundation

struct SignalLeaderboardResponse: Decodable {
    let data: SignalLeaderboardData
}

struct SignalLeaderboardData: Decodable {
    let data: [LeaderboardEntry]
    let userRank: LeaderboardEntry?
}

struct LeaderboardEntry: Decodable, Identifiable {
    let rank: Int
    let userId: String
    let username: String
    let avatarUrl: String?
    let value: Int

    var id: String { "\(rank)-\(userId)" }
}
