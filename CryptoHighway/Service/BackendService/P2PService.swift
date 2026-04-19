//
//  P2PService.swift
//  CryptoHighway
//
//  P2P Offer & Trade endpoints
//  POST /offers — create offer
//  GET  /offers — list offers
//  DELETE /offers/:id — cancel offer
//  POST /trades — execute trade
//  GET  /trades — list trades
//

import Combine
import Foundation

// MARK: - Request / Response Models

struct CreateP2POfferRequest: Encodable {
    let baseAsset: String
    let quoteAsset: String
    let unitPrice: String
    let totalQty: String
}

struct P2POffer: Identifiable, Decodable {
    let id: String
    let ownerId: String?
    let baseAsset: String?
    let quoteAsset: String?
    let unitPrice: String?
    let totalQty: String?
    let filledQty: String?
    let status: String?
    let createdAt: String?
    let updatedAt: String?
}

struct P2POfferListResponse: Decodable {
    let data: [P2POffer]
    let cursor: String?
    let limit: Int?
}

struct P2POfferSingleResponse: Decodable {
    let data: P2POffer
}

struct CreateP2PTradeRequest: Encodable {
    let offerId: String
    let qty: String
}

struct P2PTrade: Identifiable, Decodable {
    let id: String
    let offerId: String?
    let buyerId: String?
    let qty: String?
    let status: String?
    let createdAt: String?
}

struct P2PTradeListResponse: Decodable {
    let data: [P2PTrade]
    let cursor: String?
    let limit: Int?
}

struct P2PTradeSingleResponse: Decodable {
    let data: P2PTrade
}

// MARK: - Service

final class P2PService {
    static let shared = P2PService()
    private let client = APIClient()
    private init() {}

    // MARK: Offers

    /// Create a P2P offer
    func createOffer(
        baseAsset: String,
        quoteAsset: String,
        unitPrice: String,
        totalQty: String,
        bearerToken: String
    ) -> AnyPublisher<P2POfferSingleResponse, APIError> {
        let endpoint = Endpoint(path: "/offers", method: .POST)
        let body = CreateP2POfferRequest(
            baseAsset: baseAsset,
            quoteAsset: quoteAsset,
            unitPrice: unitPrice,
            totalQty: totalQty
        )
        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// List P2P offers
    func listOffers(
        limit: Int = 20,
        cursor: String? = nil,
        bearerToken: String
    ) -> AnyPublisher<P2POfferListResponse, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }

        let endpoint = Endpoint(path: "/offers", method: .GET, queryItems: queryItems)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// Cancel a P2P offer
    func cancelOffer(
        id: String,
        bearerToken: String
    ) -> AnyPublisher<EmptyResponseBody, APIError> {
        let endpoint = Endpoint(path: "/offers/\(id)", method: .DELETE)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    // MARK: Trades

    /// Execute a P2P trade (buy from an offer)
    func createTrade(
        offerId: String,
        qty: String,
        bearerToken: String
    ) -> AnyPublisher<P2PTradeSingleResponse, APIError> {
        let endpoint = Endpoint(path: "/trades", method: .POST)
        let body = CreateP2PTradeRequest(offerId: offerId, qty: qty)
        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// List P2P trades
    func listTrades(
        limit: Int = 20,
        cursor: String? = nil,
        bearerToken: String
    ) -> AnyPublisher<P2PTradeListResponse, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }

        let endpoint = Endpoint(path: "/trades", method: .GET, queryItems: queryItems)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
