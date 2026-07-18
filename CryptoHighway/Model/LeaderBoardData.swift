//
//  LeaderBoardData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.11.2025.
//

import Foundation

struct LeaderBoardData: Codable, Identifiable {
    let id: String
    let name: String?
    let username: String
    let avatarUrl: String
    let score: String
    /// Sergi sahnesi (Ryu Etkisi B5) — sahip olunan kimlik hatları
    /// ("bushido" | "tempest"). Satır kozmetiği; skora asla etki etmez.
    let identityBadges: [String]?

    var hasBushido: Bool { identityBadges?.contains("bushido") == true }
    var hasTempest: Bool { identityBadges?.contains("tempest") == true }
}
