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
    /// FAZ-5 VIP satır kozmetiği — server-embedded (VIP_ENABLED global). Frame/
    /// renk; SKORA/SIRALAMAYA ASLA ETKİ ETMEZ (pay-to-win yok — kozmetik).
    let vipTier: Int?
    let vipFrameMotif: String?
    let vipColor: String?
    /// Community Order Crest sayısı (kazanılan zafer onuru). Satır kozmetiği;
    /// skora asla etki etmez (ORDERS_ENABLED global).
    let orderCrests: Int?

    var hasBushido: Bool { identityBadges?.contains("bushido") == true }
    var hasTempest: Bool { identityBadges?.contains("tempest") == true }
}
