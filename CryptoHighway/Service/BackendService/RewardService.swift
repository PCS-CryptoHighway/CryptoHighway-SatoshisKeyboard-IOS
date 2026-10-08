//
//  RewardService.swift
//  CryptoHighway
//

import Foundation
import Combine

// MARK: - Models

struct RewardCampaignListResponse: Decodable {
    let data: [RewardCampaign]
}

struct RewardCampaign: Codable, Identifiable {
    let id: String
    let name: String
    let type: String
    let durationDays: Int?
    let isActive: Bool
    let totalPotentialRewardUsd: String?
    let maxParticipants: Int?
    let currentParticipants: Int?
    let description: String?
    let createdAt: String?

    /// SAYI POLİTİKASI §7b.2 FACT-6 — ilan edilen ödül miktarı. Asla kısaltılmaz.
    /// Eski `%.0fK P1X` half-up idi: 1.500 P1X'lik kampanya "2K P1X" ilan
    /// ediyordu (oyuncunun lehine ŞİŞİRİLMİŞ vaat).
    ///
    /// Birim (ölçüldü, Server `reward.service.ts` → `depositFunds` → `p1xBalance`):
    /// alanın adı `…Usd` ama değeri P1X'tir (70 = 70 P1X). P1X adı oyuncuya
    /// görünmez (KARAR: sanal $, 100 P1X = $1) → kesin ÷100, `$0.70`.
    var formattedReward: String {
        guard let totalPotentialRewardUsd,
              let dolar = SKCoinPara.dolarMetni(p1xMetni: totalPotentialRewardUsd, dil: AppLocale.paraDili) else { return "-" }
        return dolar
    }

    /// ZERO LAW (Doktrin 2. Kural) — katılımcı sayacı bir efor/kalabalık
    /// göstergesidir; kimse katılmamışsa "0/500" değil hedefe bakan biçim.
    /// GÖSTERİM-ONLY: max/current değerleri olduğu gibi kalır.
    var participantProgress: String {
        guard let max = maxParticipants, let current = currentParticipants else { return "" }
        return current > 0 ? "\(current)/\(max)" : ZeroLaw.toTarget(max)
    }
}

// MARK: - Service

final class RewardService {
    static let shared = RewardService()
    private let client = APIClient()
    private init() {}

    /// GET /rewards/campaigns
    func getCampaigns(bearerToken: String) -> AnyPublisher<RewardCampaignListResponse, APIError> {
        // 🎁 2026-08-25 — OYUNCU UCU. Eski yol `/rewards/campaigns` sunucuda
        // `requirePermission(..., ['ADMIN'])` taşıyordu ⇒ normal oyuncu her
        // seferinde **403** alıyor ve Rewards ekranı hiç dolmuyordu. Hiçbir
        // test kırılmıyordu: "ekran çalışmıyor" ile "bugün içerik yok" AYNI
        // şekle sahipti. Sunucuya oyuncu ucu eklendi (yalnız aktif kampanyalar,
        // admin listesi dokunulmadan) — yön kuralı: sunucu istemciye uyar.
        let endpoint = Endpoint(path: "/rewards/campaigns/active", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
