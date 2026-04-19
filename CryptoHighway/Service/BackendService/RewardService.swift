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

    var formattedReward: String {
        guard let totalPotentialRewardUsd else { return "-" }
        let value = Double(totalPotentialRewardUsd) ?? 0
        if value >= 1_000_000 { return String(format: "%.0fM P1X", value / 1_000_000) }
        if value >= 1_000 { return String(format: "%.0fK P1X", value / 1_000) }
        return String(format: "%.0f P1X", value)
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
