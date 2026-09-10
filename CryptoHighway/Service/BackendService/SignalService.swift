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
        let endpoint = Endpoint(path: "/intel/current", method: .GET)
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
        status: String? = "OPEN"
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
            path: "/intel/positions",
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
        let endpoint = Endpoint(path: "/intel/apply", method: .POST)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    // MARK: - V3 Execute Signal
    //
    // OYUNCU DAĞITIMI (2026-09-10, cuzdan-havuz ① "boruyu bağla"): `ApplySignalSheet`in
    // kaydırıcıları buradan sunucuya İNER. Eskiden istek GÖVDESİZDİ ve oyuncunun
    // kaydırdığı yüzdeler cihazda ölüyordu — sunucu sinyalin varsayılanıyla açıyordu.
    // `allocations` nil ise gövde yine boş (sunucu: sinyal varsayılanı, eski davranış).
    struct ExecuteSignalRequest: Encodable {
        struct Allocation: Encodable {
            let symbol: String
            let percentage: Double
        }
        let allocations: [Allocation]
    }

    func executeSignal(
        bearerToken: String,
        allocations: [String: Double]? = nil
    ) -> AnyPublisher<ExecuteSignalResponse, APIError> {
        let endpoint = Endpoint(path: "/intel/execute", method: .POST)
        let headers = ["Authorization": "Bearer \(bearerToken)"]
        if let allocations, !allocations.isEmpty {
            let body = ExecuteSignalRequest(
                allocations: allocations
                    .sorted { $0.key < $1.key }
                    .map { .init(symbol: $0.key, percentage: $0.value) }
            )
            return client.send(endpoint, body: body, additionalHeaders: headers)
        }
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: headers
        )
    }

    // MARK: - Can Execute Check
    func canExecute(bearerToken: String) -> AnyPublisher<
        CanExecuteResponse, APIError
    > {
        let endpoint = Endpoint(path: "/intel/can-execute", method: .GET)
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
        let endpoint = Endpoint(path: "/intel/progress", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    // MARK: - THE ROAD — seremoni ack (sunucu-otoriter tekrar koruması, F04 §5.5)
    struct StreakCeremonyAckRequest: Encodable {
        let days: [Int]
    }

    /// Basamak seremonisi GÖSTERİLDİ → `ceremonyShownAt` SUNUCUDA yazılır.
    /// Tekrar koruması DB kolonudur, `@State`/`@AppStorage` değil: yeniden
    /// kurulumda ikinci kez kutlamaz, ikinci cihazda hiç kaçırmaz.
    func ackStreakCeremony(days: [Int], bearerToken: String) -> AnyPublisher<
        StreakCeremonyAckResponse, APIError
    > {
        let endpoint = Endpoint(path: "/intel/streak/ceremony-ack", method: .POST)
        return client.send(
            endpoint,
            body: StreakCeremonyAckRequest(days: days),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    // MARK: - Reactions
    func getReactions(signalId: String, bearerToken: String) -> AnyPublisher<
        ReactionsResponse, APIError
    > {
        let endpoint = Endpoint(
            path: "/intel/\(signalId)/reactions",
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
            path: "/intel/\(signalId)/react",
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
            path: "/intel/leaderboard/streak",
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
            path: "/intel/leaderboard/executions",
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
            path: "/intel/cards",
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
