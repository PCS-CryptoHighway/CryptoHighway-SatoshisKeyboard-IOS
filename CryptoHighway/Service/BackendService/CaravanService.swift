//
//  CaravanService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 24.09.2025.
//

import Combine
import Foundation

//MARK: Get Current Caravan Rotation Request
struct GetCurrentCaravanRotationRequest: Encodable {}

//MARK: Get Current Caravan Rotation Response
struct GetCurrentCaravanRotationResponse: Decodable {
    let data: [CaravanItem]?
    let limit: Int?
    let cursor: String?
}

struct CaravanItemPurchaseRequest: Encodable {
    let type: String = "ITEM"
    let provider: String = "APPLE"
    let receipt: String  // transactionId
    let caravanItemId: String  // caravan-item-uuid
}

struct CaravanItemPurchaseResponse: Decodable {
    let success: Bool?
    let message: String?
}

final class CaravanService {
    static let shared = CaravanService()
    private let client = APIClient()
    private init() {}

    ///GET CURRENT CARAVAN ROTATION
    func getCurrentCaravanRotation(
        limit: Int,
        cursor: String? = nil,
        bearerToken: String
    ) -> AnyPublisher<GetCurrentCaravanRotationResponse, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }

        let endpoint = Endpoint(
            path: "/caravan/items/current",
            method: .GET,
            queryItems: queryItems
        )

        return client.send(
            endpoint,
            body: Optional<GetCurrentCaravanRotationRequest>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    // MARK: - NEW: Verify Purchase Function
    func verifyPurchase(
        caravanItemId: String,
        transactionId: String,
        bearerToken: String
    ) -> AnyPublisher<CaravanItemPurchaseResponse, APIError> {

        let body = CaravanItemPurchaseRequest(
            receipt: transactionId,
            caravanItemId: caravanItemId
        )

        let endpoint = Endpoint(
            path: "/purchases",
            method: .POST
        )

        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
