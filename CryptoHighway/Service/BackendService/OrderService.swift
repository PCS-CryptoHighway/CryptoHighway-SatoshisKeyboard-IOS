//
//  OrderService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 28.10.2025.
//

import Combine
import Foundation

//MARK: Create Order Request
struct CreateOrderRequest: Encodable {
    let symbol: String
    let side: String
    let type: String
    let mode: String
    let baseEnergy: String
    let price: String?
}

//MARK: Create Order Response
struct CreateOrderResponse: Decodable {
    let data: AnyCodable

    struct AnyCodable: Decodable {
        init(from decoder: Decoder) throws {
            // Accept any JSON structure
            _ = try decoder.singleValueContainer()
        }
    }
}

//MARK: Get Order Response
struct GetOrderResponse: Decodable {
    let data: [Order]
    let limit: Int?
    let cursor: String?
}

//MARK: Cancel Order Response
struct CancelOrderResponse: Decodable {
    let data: CancelOrder

    struct CancelOrder: Decodable {
        let id: String
        let status: String
    }
}

//MARK: Edit Order Request
struct EditOrderRequest: Encodable {
    let takeProfitPrice: String?
    let stopLossPrice: String?
}

//MARK: Edit Order Response
struct EditOrderResponse: Decodable{
    let data: EditOrder
    
    struct EditOrder: Decodable {
        let orderId: String
        let takeProfitPrice: String?
        let stopLossPrice: String?
    }
}

final class OrderService {
    static let shared = OrderService()
    private let client = APIClient()
    private init() {}

    /// SÖZLÜK İŞARETİ — bu build'in `side` dağarcığını sunucuya bildirir.
    ///
    /// Bu build "Long" için `REINFORCE` yazar (matematiğin doğru tarafı,
    /// bkz. SideFormatter.swift). Eski build "Long" için `ATTACK` yazardı.
    /// Aynı enum iki build'de ZIT niyet demek; sunucu LIMIT emrinin hangi
    /// tarafta bekleyeceğine bu işarete bakarak karar verir. İşaret olmadan
    /// bu build'in Long limiti (piyasanın ALTINA konur) sunucunun eski
    /// kuralında `mid ≥ limit` ile ANINDA dolardı.
    ///
    /// Neden BAŞLIK, gövde alanı değil: create-order gövde şeması sunucuda
    /// `.strict()` — yeni bir gövde alanı ESKİ sunucuda 400 üretir ve
    /// "yeni iOS + eski backend" (App Review) penceresini kırardı. Bilinmeyen
    /// bir başlık ise her iki sunucu sürümünde de sessizce yok sayılır.
    ///
    /// YALNIZ emir oluşturmada gönderilir; başka uç nokta bu başlığı okumaz.
    private static let sideSemanticsHeader = ["X-Side-Semantics": "2"]

    //MARK: Create Order
    func createOrder(
        symbol: String,
        side: String,
        type: String,
        mode: String,
        baseEnergy: String,
        price: String? = nil,
        bearerToken: String
    ) -> AnyPublisher<CreateOrderResponse, APIError> {
        let endpoint = Endpoint(path: "/processing-queue", method: .POST)
        let body = CreateOrderRequest(
            symbol: symbol,
            side: side,
            type: type,
            mode: mode,
            baseEnergy: baseEnergy,
            price: price
        )

        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
                .merging(Self.sideSemanticsHeader) { current, _ in current }
        )
    }

    //MARK: Get Orders
    func getOrders(bearerToken: String, limit: Int, cursor: String? = nil, status: String? = nil, mode: String? = nil)
        -> AnyPublisher<
            GetOrderResponse, APIError
        >
    {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]

        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        
        if let status, !status.isEmpty {
            queryItems.append(URLQueryItem(name: "query", value: "status==\(status)"))
        }
        
        if let mode, !mode.isEmpty {
            queryItems.append(
                URLQueryItem(name: "query", value: "mode==\(mode)")
            )
        }

        let endpoint = Endpoint(
            path: "/processing-queue",
            method: .GET,
            queryItems: queryItems
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    //MARK: Cancel Orders
    func cancelOrders(id: String, bearerToken: String) -> AnyPublisher<
        CancelOrderResponse, APIError
    > {
        let endpoint = Endpoint(path: "/processing-queue/\(id)/close", method: .POST)

        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )

    }
    
    //MARK: Edit Order
    func editOrder(id: String, takeProfitPrice: String?, stopLossPrice: String?, bearerToken: String)->AnyPublisher<EditOrderResponse, APIError>{
        let endpoint = Endpoint(path: "/processing-queue/\(id)", method: .PUT)
        let body = EditOrderRequest(takeProfitPrice: takeProfitPrice, stopLossPrice: stopLossPrice)
        
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
