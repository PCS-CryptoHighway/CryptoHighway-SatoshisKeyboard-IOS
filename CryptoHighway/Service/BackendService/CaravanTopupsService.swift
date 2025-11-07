//
//  CaravanTopupsService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 7.11.2025.
//

import Combine
import Foundation

//MARK: Get Caravan Topups Response
struct GetCaravanTopupsResponse: Decodable {
    let data: [CaravanTopups]?
    let cursor: String?
    let limit: Int?
}

final class CaravanTopupsService {
    static let shared = CaravanTopupsService()
    private let client = APIClient()
    private init() {}

    func getCaravanTopups(
        limit: Int,
        cursor: String? = nil,
        query: String? = nil,
        bearerToken: String
    ) -> AnyPublisher<GetCaravanTopupsResponse, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        
        if let query, !query.isEmpty {
            queryItems.append(URLQueryItem(name: "query", value: "currency==\(query)"))
        }

        let endpoint = Endpoint(
            path: "/caravan/topups",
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
