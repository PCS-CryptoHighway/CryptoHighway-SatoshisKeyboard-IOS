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
    var formattedReward: String {
        guard let totalPotentialRewardUsd else { return "-" }
        return "\(TrueScale.exactAmount(totalPotentialRewardUsd)) P1X"
    }

    var participantProgress: String {
        guard let max = maxParticipants, let current = currentParticipants else { return "" }
        return "\(current)/\(max)"
    }
}

// MARK: - Service

final class RewardService {
    static let shared = RewardService()
    private let client = APIClient()
    private init() {}

    /// GET /rewards/campaigns
    func getCampaigns(bearerToken: String) -> AnyPublisher<RewardCampaignListResponse, APIError> {
        let endpoint = Endpoint(path: "/rewards/campaigns", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
