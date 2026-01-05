//
//  GamesService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.01.2026.
//

import Combine
import Foundation

struct GetGamesResponse: Decodable {
    let data: [GameModel]
    let cursor: String?
    let limit: Int?
}

final class GamesService {
    static let shared = GamesService()
    private let client = APIClient()
    private init() {}

    func getGames(limit: Int, cursor: String?, bearerToken: String)
        -> AnyPublisher<GetGamesResponse, APIError>
    {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        let endpoint = Endpoint(
            path: "/games",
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
