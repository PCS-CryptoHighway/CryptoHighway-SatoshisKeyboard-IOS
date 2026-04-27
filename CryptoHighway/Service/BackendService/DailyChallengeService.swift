//
//  DailyChallengeService.swift
//  CryptoHighway
//
//  Plan §16.3 — Daily LFA Challenge backend integration.
//  GET /daily-challenge/today returns deterministic UTC-day modifier.
//

import Foundation
import Combine

struct DailyChallengeModifier: Decodable, Equatable {
    let id: String
    let title: String
    let description: String
    let bonusMultiplier: Double
    let targetScore: Int
}

struct DailyChallengeData: Decodable, Equatable {
    let date: String
    let modifier: DailyChallengeModifier
    let resetsAt: String
    let serverTime: String
}

private struct DailyChallengeWrapper: Decodable {
    let data: DailyChallengeData
}

// MARK: - Phase 2 — Status + Claim

struct DailyChallengeStatus: Decodable, Equatable {
    let date: String
    let modifier: DailyChallengeModifier
    let currentChain: Int
    let targetChain: Int
    let hasMet: Bool
    let claimed: Bool
    let rewardP1x: Int
}

struct DailyChallengeClaimResult: Decodable, Equatable {
    let success: Bool
    let alreadyClaimed: Bool
    let rewardP1x: Int
    let newP1xBalance: String?
    let reason: String?
}

private struct DailyChallengeStatusWrapper: Decodable {
    let data: DailyChallengeStatus
}

private struct DailyChallengeClaimWrapper: Decodable {
    let data: DailyChallengeClaimResult
}

final class DailyChallengeService {
    static let shared = DailyChallengeService()
    private let client = APIClient()
    private init() {}

    /// GET /daily-challenge/today
    func getToday(bearerToken: String) -> AnyPublisher<DailyChallengeData, APIError> {
        let endpoint = Endpoint(path: "/daily-challenge/today", method: .GET)
        let publisher: AnyPublisher<DailyChallengeWrapper, APIError> = client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    /// GET /daily-challenge/status — user's current chain progress + claim state
    func getStatus(bearerToken: String) -> AnyPublisher<DailyChallengeStatus, APIError> {
        let endpoint = Endpoint(path: "/daily-challenge/status", method: .GET)
        let publisher: AnyPublisher<DailyChallengeStatusWrapper, APIError> = client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    /// POST /daily-challenge/claim — server verifies threshold, grants P1X
    func claim(bearerToken: String) -> AnyPublisher<DailyChallengeClaimResult, APIError> {
        let endpoint = Endpoint(path: "/daily-challenge/claim", method: .POST)
        let publisher: AnyPublisher<DailyChallengeClaimWrapper, APIError> = client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }
}
