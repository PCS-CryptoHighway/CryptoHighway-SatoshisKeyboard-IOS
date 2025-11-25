//
//  LeaderBoardsService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.11.2025.
//

import Combine
import Foundation

struct GetLeaderBoardResponse: Decodable {
    let data: [LeaderBoardData]
    let cursor: String?
    let limit: Int?
}

final class LeaderBoardsService {
    static let shared = LeaderBoardsService()
    private let client = APIClient()
    private init() {}

    //MARK: Get List LeaderBoard
    func getLeaderBoard(
        title: String,
        limit: Int,
        cursor: String?,
        queries: [String]?,
        bearerToken: String
    )
        -> AnyPublisher<GetLeaderBoardResponse, APIError>
    {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        
        if let queries {
            for q in queries where !q.isEmpty {
                queryItems.append(URLQueryItem(name: "query", value: q))
            }
        }
        
        let endpoint = Endpoint(
            path: "/leaderboards/\(title)",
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
