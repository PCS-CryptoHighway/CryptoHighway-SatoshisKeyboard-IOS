import Foundation

struct AdminRewardConfig: Decodable, Identifiable {
    let id: String
    let leaderboardId: String?
    let periodType: String?
    let isActive: Bool?
    let tiers: [AdminRewardTier]?
    let createdAt: String?
    let updatedAt: String?
}

struct AdminRewardTier: Decodable, Identifiable {
    var id: String? = UUID().uuidString
    let minRank: Int
    let maxRank: Int
    let rewards: [AdminRewardItem]?
}

struct AdminRewardItem: Decodable, Encodable {
    let type: String
    let amount: Double
    let itemCode: String?
}

struct AdminRewardTierInput: Encodable {
    let minRank: Int
    let maxRank: Int
    let rewards: [AdminRewardItem]
}

struct CreateRewardConfigRequest: Encodable {
    let leaderboardId: String
    let periodType: String
    let isActive: Bool?
    let tiers: [AdminRewardTierInput]
}

struct UpdateRewardConfigRequest: Encodable {
    let isActive: Bool?
    let tiers: [AdminRewardTierInput]?
}

struct AdminRewardConfigListResponse: Decodable {
    let data: [AdminRewardConfig]
}

struct AdminRewardConfigResponse: Decodable {
    let data: AdminRewardConfig
}

struct AdminRewardDistribution: Decodable, Identifiable {
    let id: String
    let leaderboardId: String?
    let periodType: String?
    let periodStart: String?
    let status: String?
    let processedAt: String?
    let createdAt: String?
}

struct AdminRewardDistributionListResponse: Decodable {
    let data: [AdminRewardDistribution]
}

struct ManualDistributionRequest: Encodable {
    let leaderboardId: String
    let periodType: String
    let offsetDays: Int?
}

struct ManualDistributionResponse: Decodable {
    let status: String?
    let distributedCount: Int?
}
