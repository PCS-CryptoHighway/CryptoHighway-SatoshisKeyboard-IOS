//
//  StatisticsService.swift
//  CryptoHighway
//

import Foundation
import Combine

// MARK: - Models

struct UserLeaderboardStatistics: Codable {
    let daily: PeriodBestRanks
    let weekly: PeriodBestRanks
    let monthly: PeriodBestRanks
    let allTime: AllTimeRankInfo
}

struct PeriodBestRanks: Codable {
    let periodType: String
    let bestRanks: [UserPastRankEntry]
}

struct UserPastRankEntry: Codable, Identifiable {
    let periodStart: String
    let rank: Int
    let score: String

    var id: String { "\(periodStart)-\(rank)" }

    var formattedScore: String {
        let value = Double(score) ?? 0
        if value >= 1_000_000 { return String(format: "%.1fM", value / 1_000_000) }
        if value >= 1_000 { return String(format: "%.1fK", value / 1_000) }
        return String(format: "%.0f", value)
    }

    var formattedPeriod: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: periodStart) else { return periodStart }
        let display = DateFormatter()
        display.dateStyle = .medium
        display.timeStyle = .none
        return display.string(from: date)
    }
}

struct AllTimeRankInfo: Codable {
    let periodType: String
    let rank: Int?
    let score: String?

    var formattedScore: String {
        guard let score else { return "-" }
        let value = Double(score) ?? 0
        if value >= 1_000_000 { return String(format: "%.1fM", value / 1_000_000) }
        if value >= 1_000 { return String(format: "%.1fK", value / 1_000) }
        return String(format: "%.0f", value)
    }
}

struct StatisticsResponse: Decodable {
    let data: UserLeaderboardStatistics
}

// MARK: - Service

final class StatisticsService {
    static let shared = StatisticsService()
    private let client = APIClient()
    private init() {}

    /// GET /statistics/{userId}/{title}
    func getStatistics(userId: String, title: String, bearerToken: String) -> AnyPublisher<StatisticsResponse, APIError> {
        let endpoint = Endpoint(path: "/statistics/\(userId)/\(title)", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
