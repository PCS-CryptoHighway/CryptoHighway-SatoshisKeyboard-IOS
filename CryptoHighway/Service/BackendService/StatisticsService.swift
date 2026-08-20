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
        // SAYI POLİTİKASI §7b.5 — HALF-UP İHLALİ FIX (2026-08-20).
        // bestScore 1_999_999 iken ekran "2.0M" yazıyordu: oyuncuya YAPMADIĞI
        // işin kredisi. Kanonik geçit floor'lar → "1.9M". EFFORT sınıfı sayı
        // asla yukarı yuvarlanmaz.
        formatToShortNumber(Double(score) ?? 0)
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
        // SAYI POLİTİKASI §7b.5 — HALF-UP İHLALİ FIX (2026-08-20).
        // bestScore 1_999_999 iken ekran "2.0M" yazıyordu: oyuncuya YAPMADIĞI
        // işin kredisi. Kanonik geçit floor'lar → "1.9M". EFFORT sınıfı sayı
        // asla yukarı yuvarlanmaz.
        return formatToShortNumber(Double(score) ?? 0)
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
