//
//  ExchangeService.swift
//  CryptoHighway
//
//  V3 Exchange endpoints
//  POST /v3/exchange/list — list an item on exchange
//  POST /v3/exchange/buy/:orderId — buy an item from exchange
//

import Combine
import Foundation

// MARK: - Request / Response Models

struct ExchangeListRequest: Encodable {
    let userItemId: String
    let priceP1x: String
}

struct ExchangeOrder: Identifiable, Decodable {
    let id: String
    let sellerId: String?
    let userItemId: String?
    let priceP1x: String?
    let status: String?
    let createdAt: String?
}

struct ExchangeOrderResponse: Decodable {
    let data: ExchangeOrder
}

// MARK: - Service

final class ExchangeService {
    static let shared = ExchangeService()
    private let client = APIClient()
    private init() {}

    /// List an item on the exchange
    func listItem(
        userItemId: String,
        priceP1x: String,
        bearerToken: String
    ) -> AnyPublisher<ExchangeOrderResponse, APIError> {
        let endpoint = Endpoint(path: "/v3/exchange/list", method: .POST)
        let body = ExchangeListRequest(userItemId: userItemId, priceP1x: priceP1x)
        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// Buy an item from the exchange
    func buyItem(
        orderId: String,
        bearerToken: String
    ) -> AnyPublisher<ExchangeOrderResponse, APIError> {
        let endpoint = Endpoint(path: "/v3/exchange/buy/\(orderId)", method: .POST)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
