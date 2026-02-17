//
//  TradeService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.02.2026.
//

import Combine
import Foundation

struct GetUserTradeHistoryResponse: Decodable {
    let data: [TradeHistoryData]
    let cursor: String?
    let limit: Int?
}

final class TradeService {
    static let shared = TradeService()
    private let client = APIClient()
    private init () {}
    
    //MARK: Get User Trade History
    func getUserTradeHistory(limit: Int, cursor: String?, bearerToken: String) -> AnyPublisher<GetUserTradeHistoryResponse, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        
        let endpoint = Endpoint(path: "/marketplace/trades/me", method: .GET, queryItems: queryItems)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
