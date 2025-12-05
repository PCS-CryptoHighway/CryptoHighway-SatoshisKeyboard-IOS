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
}
