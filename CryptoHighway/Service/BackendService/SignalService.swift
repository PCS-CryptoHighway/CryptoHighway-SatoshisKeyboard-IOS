//
//  SignalService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.11.2025.
//

import Combine
import Foundation

struct SignalResponse: Decodable {
    let data: SignalData
}

struct SignalPositionsResponse: Decodable {
    let data: [Position]
    let limit: Int?
    let cursor: String?
}

struct ApplySignalResponse: Decodable {
    let data: ApplySignalData
}

final class SignalService {
    static let shared = SignalService()
    private let client = APIClient()
    private init() {}

    //MARK: Get Current Signal
    func getCurrentSignal(bearerToken: String) -> AnyPublisher<
        SignalResponse, APIError
    > {
        let endpoint = Endpoint(path: "/signals/current", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func getSignalPositions(
        bearerToken: String,
        limit: Int,
        cursor: String? = nil,
        status: String? = "OPEN",
    ) -> AnyPublisher<SignalPositionsResponse, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]

        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }

        if let status, !status.isEmpty {
            queryItems.append(
                URLQueryItem(name: "query", value: "status==\(status)")
            )
        }

        let endpoint = Endpoint(
            path: "/signals/positions",
            method: .GET,
            queryItems: queryItems
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func applySignal(bearerToken: String) -> AnyPublisher<
        ApplySignalResponse, APIError
    > {
        let endpoint = Endpoint(path: "/signals/apply", method: .POST)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    // MARK: - V3 Execute Signal
    func executeSignal(bearerToken: String) -> AnyPublisher<
        ExecuteSignalResponse, APIError
    > {
        let endpoint = Endpoint(path: "/signals/execute", method: .POST)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    // MARK: - Can Execute Check
    func canExecute(bearerToken: String) -> AnyPublisher<
        CanExecuteResponse, APIError
    > {
        let endpoint = Endpoint(path: "/signals/can-execute", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    // MARK: - Signal Progress (Streak, XP, Level)
    func getSignalProgress(bearerToken: String) -> AnyPublisher<
        SignalProgressResponse, APIError
    > {
        let endpoint = Endpoint(path: "/signals/progress", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    // MARK: - Reactions
    func getReactions(signalId: String, bearerToken: String) -> AnyPublisher<
        ReactionsResponse, APIError
    > {
        let endpoint = Endpoint(
            path: "/signals/\(signalId)/reactions",
            method: .GET
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func sendReaction(signalId: String, emoji: String, bearerToken: String) -> AnyPublisher<
        ReactResponse, APIError
    > {
        let endpoint = Endpoint(
            path: "/signals/\(signalId)/react",
            method: .POST
        )
        return client.send(
            endpoint,
            body: ["emoji": emoji],
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    // MARK: - Leaderboard
    func getStreakLeaderboard(limit: Int = 50, bearerToken: String) -> AnyPublisher<
        SignalLeaderboardResponse, APIError
    > {
        let endpoint = Endpoint(
            path: "/signals/leaderboard/streak",
            method: .GET,
            queryItems: [URLQueryItem(name: "limit", value: String(limit))]
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func getExecutionsLeaderboard(limit: Int = 50, bearerToken: String) -> AnyPublisher<
        SignalLeaderboardResponse, APIError
    > {
        let endpoint = Endpoint(
            path: "/signals/leaderboard/executions",
            method: .GET,
            queryItems: [URLQueryItem(name: "limit", value: String(limit))]
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    // MARK: - Signal History Cards
    func getSignalCards(
        limit: Int = 20,
        cursor: String? = nil,
        includeCurrent: Bool = true,
        bearerToken: String
    ) -> AnyPublisher<SignalCardsResponse, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "includeCurrent", value: String(includeCurrent)),
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        let endpoint = Endpoint(
            path: "/signals/cards",
            method: .GET,
            queryItems: queryItems
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
