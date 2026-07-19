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
    /// ("bushido" | "tempest" | "tetsu"). Satır kozmetiği; skora asla etki etmez.
    let identityBadges: [String]?
    /// Dalga 5 — kazanılmış set unvanı (STILL HAND / STORMBORN / UNBROKEN);
    /// yalnız 5/5 tamamlayanda döner. brandGold kanon (kazanılan dil).
    let identityTitle: String?

    var hasBushido: Bool { identityBadges?.contains("bushido") == true }
    var hasTempest: Bool { identityBadges?.contains("tempest") == true }
}
