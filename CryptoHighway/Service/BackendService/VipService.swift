//
//  VipService.swift
//  CryptoHighway
//
//  FAZ-5 — VIP / Abonelik Derinliği okuma katmanı.
//  GET  /vip/status     → VipStatus { available, tier, lifetimePoints, ... }
//  POST /vip/cosmetics   → { <userId>: {tier, frameMotif, color} }  (leaderboard)
//
//  Server-authoritative. VIP = kozmetik + konfor (STIPEND) — ASLA pay-to-win;
//  leaderboard puanı VIP'ten etkilenmez. available:false → ekran/giriş görünmez.
//

import Combine
import Foundation

struct VipNextTierDTO: Decodable {
    let tier: Int
    let name: String
    let pointsNeeded: Int
}

struct VipStatusData: Decodable {
    let available: Bool
    let tier: Int?
    let tierName: String?
    let lifetimePoints: Int?
    let frameMotif: String?
    let color: String?
    let monthlyStipendGold: Int?
    let activePerksEnabled: Bool?
    let nextTier: VipNextTierDTO?
    let pointsIntoTier: Int?
    let pointsForNextTier: Int?
}

struct VipStatusResponse: Decodable { let data: VipStatusData }

struct VipCosmeticDTO: Decodable {
    let tier: Int
    let frameMotif: String?
    let color: String?
}

struct VipCosmeticsResponse: Decodable { let data: [String: VipCosmeticDTO] }

struct VipCosmeticsBody: Encodable { let userIds: [String] }

final class VipService {
    static let shared = VipService()
    private let client = APIClient()
    private init() {}

    func getStatus(bearerToken: String) -> AnyPublisher<VipStatusResponse, APIError> {
        let endpoint = Endpoint(path: "/vip/status", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// Leaderboard satır kozmetiği (score-safe) — bir kullanıcı kümesi için.
    func getCosmetics(userIds: [String], bearerToken: String) -> AnyPublisher<VipCosmeticsResponse, APIError> {
        let endpoint = Endpoint(path: "/vip/cosmetics", method: .POST)
        return client.send(
            endpoint,
            body: VipCosmeticsBody(userIds: userIds),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
