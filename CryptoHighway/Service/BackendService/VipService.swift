//
//  VipService.swift
//  CryptoHighway
//
//  FAZ-5 — VIP / Abonelik Derinliği okuma katmanı.
//  GET  /vip/status     → VipStatus { available, tier, lifetimePoints, tiers?, ... }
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

/// İÇ-A10 (2026-09-04) — 5/5 kademe merdiveni. Sunucu `vipTierConfig`ten
/// yalnız `active:true` kademeleri, `tier` artan sırada yollar. Ad · eşik ·
/// motif · renk TEK KAYNAK sunucudur; iOS'ta hiçbir eşik literali yaşamaz
/// (uydurma oran yasağı). Kapalı kademe listede yoktur → "yakında" doğmaz.
struct VipTierDTO: Decodable {
    let tier: Int
    let name: String
    let minPoints: Int
    let frameMotif: String?
    let color: String?
    /// 🔴 SUNUCU GÖNDERİYORDU, İSTEMCİ DÜŞÜRÜYORDU (2026-09-13).
    ///
    /// `vip.service.ts` merdiven sorgusu her kademe için
    /// `monthlyStipendGold` SEÇİYOR ve yolluyor. Bu yapı o alanı
    /// çözümlemediği için merdiven basamakları yalnız EŞİK gösteriyordu:
    /// oyuncu 5K · 20K · 60K · 150K puanlık PARALI bir merdiven görüyor ve
    /// hiçbir basamağın ne verdiğini öğrenemiyordu (`karne/probe/vip.png`).
    ///
    /// ⚠ Oyunun kendi standardı bunun tersi: günlük ödül ekranı
    ///   *"All 28 rewards are shown up front. No chance, no surprises."*
    ///   diyor. Para yüzeyinde vaat KAPALI duramaz.
    let monthlyStipendGold: Int?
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
    /// İÇ-A10 — merdiven. Opsiyonel: eski sunucu `tiers` yollamaz → nil,
    /// decode kırılmaz, ekran mevcut "şu an + sonraki" hâlinde kalır.
    let tiers: [VipTierDTO]?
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
