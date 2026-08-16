//
//  StoreItemsService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 23.09.2025.
//

import Combine
import Foundation

//MARK: Get Store Items Response
struct GetStoreItemsResponse: Decodable {
    let data: [StoreItem]?
    let limit: Int?
    let cursor: String?
}

struct EmptyRequestBody: Encodable {}

//MARK: Buy Store Items Response
struct EmptyResponseBody: Decodable {}

//MARK: Bid Store Item Request
struct BidStoreItemRequest: Encodable {
    let bid: String
}

//MARK: Market Buy
/// İki giriş yolu (en az biri zorunlu):
///   A) Direct — itemCode + level (örn. "Buy 15 Boost Scrolls" entry)
///   B) Reference — referenceStoreItemId (per-order tap UX, server resolve eder)
struct MarketBuyRequest: Encodable {
    let itemCode: String?
    let level: Int?
    let referenceStoreItemId: String?
    let quantity: Int
}

struct MarketBuyResult: Decodable {
    let filledQuantity: Int
    let totalGoldSpent: String      // Decimal string
    let orderCount: Int
    let avgPrice: String            // Decimal string
    let partial: Bool
}

struct MarketBuyResponse: Decodable {
    let data: MarketBuyResult
}

//MARK: Bid Store Item Response
// Backend "bid" artık order-book BUY LIMIT order yerleştiriyor (manuel offer/accept
// modeli order-book ile birleştirildi — store split-brain fix #6/#7). Response shape
// değişti; eski BidStoreItem shape'i eşleşmezse data=nil olur ve decode CRASH ETMEZ.
// (iOS manuel-bid UX rework'ü ayrı bir ürün kararı — order-book artık "fiyatından al"ı sağlıyor.)
struct BidStoreItemResponse: Decodable {
    let data: BidStoreItem?
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        data = try? c.decodeIfPresent(BidStoreItem.self, forKey: .data)
    }
    private enum CodingKeys: String, CodingKey { case data }
}

//MARK: Get User Store Bids
struct GetUserStoreBidsResponse: Decodable {
    let data: [BidStoreItem]?
    let limit: Int?
    let cursor: String?
}

//MARK: Create Store Item Request
struct CreateStoreItemRequest: Encodable {
    let userItemId: String
    let price: String
    let quantity: Int?
    let note: String?
}

//MARK: Create Store Item Response
struct CreateStoreItemResponse: Decodable {
    let data: StoreItem?
}

//MARK: Get User Store Items
struct GetUserStoreItemsResponse: Decodable {
    let data: [UserStoreItem]
    let limit: Int?
    let cursor: String?
}

//MARK: Get User Store Items Bids
struct GetUserStoreItemsBidsResponse: Decodable {
    let data: [BidStoreItem]
    let limit: Int?
    let cursor: String?
}

struct GetUserStoreBids: Decodable {
    let data: [UserStoreBids]
    let limit: Int?
    let cursor: String?
}

//MARK: Accept Bid
struct AcceptOrRejectBidResponse: Decodable {
    let data: BidStoreItem
}

final class StoreItemsService {
    static let shared = StoreItemsService()
    private let client = APIClient()
    private init() {}

    ///GET STORE ITEMS
    func getStoreItems(
        limit: Int,
        bearerToken: String,
        cursor: String? = nil,
        searchText: String? = nil,
        sort: String? = nil,
        gameId: String? = nil
    ) -> AnyPublisher<GetStoreItemsResponse, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        if let searchText, !searchText.isEmpty {
            queryItems.append(URLQueryItem(name: "search", value: searchText))
        }
        if let sort, !sort.isEmpty {
            queryItems.append(
                URLQueryItem(name: "sort", value: "price:\(sort)")
            )
        }
        if let gameId, !gameId.isEmpty {
            queryItems.append(
                URLQueryItem(name: "query", value: "item.gameId==\(gameId)")
            )
        }

        let endpoint = Endpoint(
            path: "/store/items",
            method: .GET,
            queryItems: queryItems
        )

        // Pass a typed `nil` so the compiler can infer RequestBody without sending a body
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: [
                "Authorization": "Bearer \(bearerToken)"
            ]
        )
    }

    ///BUY STORE ITEMS
    func buyStoreItem(id: String, bearerToken: String) -> AnyPublisher<
        EmptyResponseBody, APIError
    > {
        let endpoint = Endpoint(
            path: "/store/items/\(id)/purchase",
            method: .POST
        )

        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// MARKET-BUY: cascading fill — kullanıcı specific order seçmez.
    /// Direct path: itemCode + level + quantity (referenceStoreItemId nil).
    /// Reference path: referenceStoreItemId + quantity (itemCode/level nil — server resolve eder).
    func marketBuyStoreItem(
        itemCode: String? = nil,
        level: Int? = nil,
        referenceStoreItemId: String? = nil,
        quantity: Int,
        bearerToken: String
    ) -> AnyPublisher<MarketBuyResponse, APIError> {
        let endpoint = Endpoint(
            path: "/store/items/market-buy",
            method: .POST
        )
        let body = MarketBuyRequest(
            itemCode: itemCode,
            level: level,
            referenceStoreItemId: referenceStoreItemId,
            quantity: quantity
        )

        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    ///BID STORE ITEM
    func bidStoreItem(id: String, bid: String, bearerToken: String)
        -> AnyPublisher<BidStoreItemResponse, APIError>
    {
        let endpoint = Endpoint(path: "/store/items/\(id)/bid", method: .POST)
        let body = BidStoreItemRequest(bid: bid)

        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    ///GET USER STORE BIDS
    func getUserStoreBids(
        limit: Int,
        bearerToken: String,
        cursor: String? = nil,
        userId: String
    ) -> AnyPublisher<GetUserStoreBidsResponse, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }

        let endpoint = Endpoint(
            path: "/users/\(userId)/store/bids",
            method: .GET,
            queryItems: queryItems
        )

        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    ///DELETE STORE ITEM
    func deleteStoreItem(id: String, bearerToken: String) -> AnyPublisher<
        EmptyResponseBody, APIError
    > {
        let endpoint = Endpoint(path: "/store/items/\(id)", method: .DELETE)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    ///CREATE STORE ITEM
    func createStoreItem(
        bearerToken: String,
        userItemId: String,
        price: String,
        quantity: Int?,
        note: String?
    ) -> AnyPublisher<CreateStoreItemResponse, APIError> {
        let endpoint = Endpoint(path: "/store/items", method: .POST)
        let body = CreateStoreItemRequest(
            userItemId: userItemId,
            price: price,
            quantity: quantity,
            note: note
        )
        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    //MARK: GET USER STORE ITEM
    func getUserStoreItems(
        userId: String,
        limit: Int,
        cursor: String? = nil,
        bearerToken: String
    ) -> AnyPublisher<GetUserStoreItemsResponse, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "query", value: "status==ACTIVE")
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }

        let endpoint = Endpoint(
            path: "/users/\(userId)/store/items",
            method: .GET,
            queryItems: queryItems
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    //MARK: GET USER STORE ITEMS BID
    func getUserStoreItemsBids(
        userId: String,
        limit: Int,
        cursor: String? = nil,
        bearerToken: String
    ) -> AnyPublisher<GetUserStoreItemsBidsResponse, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "query", value: "status==PLACED")
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }

        let endpoint = Endpoint(
            path: "/users/\(userId)/store/items/bids",
            method: .GET,
            queryItems: queryItems
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
    
    //MARK: GET USER STORE BIDS
    func getUserStoreBids(userId: String, limit: Int, cursor: String? = nil, bearerToken :String)-> AnyPublisher<GetUserStoreBids, APIError>{
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        
        let endpoint = Endpoint(path: "/users/\(userId)/store/bids", method: .GET, queryItems: queryItems)
        
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    //MARK: ACCEPT BID
    func acceptBid(id: String, userId: String ,bearerToken: String)->AnyPublisher<AcceptOrRejectBidResponse, APIError>{
        let endpoint = Endpoint(path: "/users/\(userId)/store/items/bids/\(id)/accept", method: .POST)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    func rejectBid(id: String, userId: String ,bearerToken: String)->AnyPublisher<AcceptOrRejectBidResponse, APIError>{
        let endpoint = Endpoint(path: "/users/\(userId)/store/items/bids/\(id)/reject", method: .POST)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    //MARK: CANCEL BID (giden teklifi geri çek)
    //
    // 🔴 NEDEN VAR (2026-08-17): teklif verilirken oyuncunun P1X'i REZERVE
    // ediliyor. Sunucu tarafındaki iptal ucu ölü bir tabloyu yazdığı için
    // HER ZAMAN 409 dönüyordu ve emirlere `expiresAt` konmuyordu (prod:
    // 91/91 null) — yani teklif ne görünüyor ne iptal edilebiliyor ne de
    // süresi doluyordu. Sunucu onarıldı; ama İSTEMCİDE bu çağrı HİÇ YOKTU,
    // yani oyuncu parasını yine çözemiyordu. Zincirin son halkası budur.
    //
    // ⚠ Rota accept/reject'ten FARKLI: onlar `/store/items/bids/...` (GELEN
    // teklif), bu `/store/bids/...` (GİDEN teklif). Karıştırmak 404 verir.
    func cancelBid(id: String, userId: String, bearerToken: String) -> AnyPublisher<AcceptOrRejectBidResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/store/bids/\(id)/cancel", method: .POST)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
