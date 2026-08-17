//
//  MarketPlaceService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.01.2026.
//

import Combine
import Foundation

struct GetPairsResponse: Decodable {
    let data: [PairData]
}

struct GetPairSnapshotResponse: Decodable {
    let data: PairSnapshotData
}

struct GetMarketQuoteResponse: Decodable {
    let data: MarketQuoteData
}

struct BuyAnItemRequest: Encodable {
    let techNetworkId: String
    let quantity: Int
}

struct BuyAnItemResponse: Decodable {
    let data: BuyAnItemData
}

struct MarketPlaceCreateOrderRequest: Encodable {
    let techNetworkId: String
    let side: String
    let type: String
    let price: String
    let quantity: Int
    let expiresAt: String
}

struct MarketPlaceCreateOrderResponse: Decodable {
    let data: MarketPlaceOrderData
}

final class MarketPlaceService {
    static let shared = MarketPlaceService()
    private let client = APIClient()
    private init() {}

    func getPairs(bearerToken: String) -> AnyPublisher<GetPairsResponse, APIError> {
        let endpoint = Endpoint(path: "/marketplace/pairs", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func getPairSnapshot(bearerToken: String, pairId: String) -> AnyPublisher<GetPairSnapshotResponse, APIError> {
        let endpoint = Endpoint(path: "/marketplace/snapshot/\(pairId)", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func getMarketQuote(bearerToken: String, tradePairId: String, side: String, quantity: String) -> AnyPublisher<GetMarketQuoteResponse, APIError> {
        let queryItems = [
            URLQueryItem(name: "techNetworkId", value: tradePairId),
            URLQueryItem(name: "side", value: side),
            URLQueryItem(name: "quantity", value: quantity)
        ]
        let endpoint = Endpoint(path: "/marketplace/market/quote", method: .GET, queryItems: queryItems)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func buyAnItem(bearerToken: String, tradePairId: String, quantity: Int) -> AnyPublisher<BuyAnItemResponse, APIError> {
        let endpoint = Endpoint(path: "/marketplace/market/buy", method: .POST)
        let requestBody = BuyAnItemRequest(techNetworkId: tradePairId, quantity: quantity)
        
        return client.send(
            endpoint,
            body: requestBody,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
    
    func sellAnItem(bearerToken: String, tradePairId: String, quantity: Int) -> AnyPublisher<BuyAnItemResponse, APIError> {
        let endpoint = Endpoint(path: "/marketplace/market/sell", method: .POST)
        let requestBody = BuyAnItemRequest(techNetworkId: tradePairId, quantity: quantity)
        
        return client.send(endpoint, body: requestBody, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    //MARK: ORDERS
    func createOrder(bearerToken: String, tradePairId: String, side: String, type: String, price: String, quantity: Int, expiresAt: String) -> AnyPublisher<MarketPlaceCreateOrderResponse, APIError> {
        let endpoint = Endpoint(path: "/marketplace/deployments", method: .POST)
        let requestBody = MarketPlaceCreateOrderRequest(techNetworkId: tradePairId, side: side, type: type, price: price, quantity: quantity, expiresAt: expiresAt)
        
        return client.send(endpoint, body: requestBody, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    //MARK: MY ORDERS — "EMİRLERİM" (2026-08-17)
    //
    // 🔴 Bu iki uç SUNUCUDA ZATEN VARDI ve istemci İKİSİNİ DE çağırmıyordu:
    //   GET    /marketplace/deployments      → kendi emirlerim
    //   DELETE /marketplace/deployments/:id  → emri geri çek (rezerv iade)
    // Yani eksik olan tesisat değil YÜZEYDİ. Oyuncunun kilitli P1X'i
    // görünmez ve geri alınamaz kalıyordu (prod: 91/91 emirde expiresAt yok).
    func getMyOrders(bearerToken: String, limit: Int = 50, cursor: String? = nil) -> AnyPublisher<MarketOrdersResponse, APIError> {
        var queryItems: [URLQueryItem] = [URLQueryItem(name: "limit", value: String(limit))]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        let endpoint = Endpoint(path: "/marketplace/deployments", method: .GET, queryItems: queryItems)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func cancelOrder(bearerToken: String, orderId: String) -> AnyPublisher<EmptyResponseBody, APIError> {
        let endpoint = Endpoint(path: "/marketplace/deployments/\(orderId)", method: .DELETE)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
