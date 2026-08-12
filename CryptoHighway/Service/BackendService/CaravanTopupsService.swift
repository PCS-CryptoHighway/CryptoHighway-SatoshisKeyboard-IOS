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

struct CaravanTopupPurchaseRequest: Encodable {
    let type: String = "TOPUP"
    let provider: String = "APPLE"
    let receipt: String
    let topupId: String
}

struct PurchaseVerificationResponse: Decodable {
    let success: Bool?
    let message: String?
    /// Sunucu yanıtı `{ data: <Purchase> }` sarmalıyla gelir
    /// (`purchase.controller.ts:19`). Eskiden bu sarmal hiç okunmuyordu.
    let data: PurchaseVerificationData?
}

/// Yanıt gövdesinin okunan tek alanı: bu çağrıda GERÇEKTEN teslim edildi mi.
/// `purchase.service.ts` üç dönüş noktasını etiketler — idempotent replay ve
/// yarış-kaybı `false`, tek gerçek grant dalı `true`.
struct PurchaseVerificationData: Decodable {
    let delivered: Bool?
}

/// Paket tesliminin üç dürüst hâli — abonelikteki
/// `SubscriptionGrantOutcome` kalıbının paket karşılığı.
enum PackDeliveryOutcome {
    /// Bu çağrıda gerçekten teslim edildi → tören hak edildi.
    case delivered
    /// Sunucu "zaten sende, bir şey vermedim" dedi → tören OYNAMAZ.
    case alreadyOwned
    /// Sunucu bu alanı bilmiyor (eski sürüm) → eski davranış korunur.
    case unreported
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
            queryItems.append(
                URLQueryItem(name: "query", value: "currency==\(query)")
            )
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

    // MARK: - NEW: Verify Purchase Function
    func verifyPurchase(
        topupId: String,
        transactionId: String,
        bearerToken: String
    ) -> AnyPublisher<PurchaseVerificationResponse, APIError> {

        let body = CaravanTopupPurchaseRequest(
            receipt: transactionId,
            topupId: topupId
        )

        let endpoint = Endpoint(
            path: "/purchases",
            method: .POST
        )

        return client.send(
            endpoint,
            body: body,  // Body'yi gönderiyoruz
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
