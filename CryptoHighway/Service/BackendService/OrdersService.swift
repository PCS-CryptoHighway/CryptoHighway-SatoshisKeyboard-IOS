//
//  OrdersService.swift
//  CryptoHighway
//
//  Community — Doctrine Orders (aidiyet). GET /orders/standings → haftalık
//  Convergence: 3 Order (BUSHIDO/TEMPEST/TETSU), per-capita, senin katkın+rank.
//  Order SUNUCUDA sahip olunan identity item'larından türer (client değil).
//  available:false → yüzey görünmez (çift karanlık).
//

import Combine
import Foundation

struct OrderStandingDTO: Decodable, Identifiable {
    let order: String       // BUSHIDO | TEMPEST | TETSU
    let points: Int
    let members: Int
    let perCapita: Int
    var id: String { order }
}

struct OrderMeDTO: Decodable {
    let order: String
    let points: Int
    let rank: Int?
}

struct OrderFeedItemDTO: Decodable, Identifiable {
    let username: String
    let kind: String    // CHAIN | DROP
    let label: String
    let at: String
    var id: String { "\(username)-\(at)-\(label)" }
}

struct OrderVanguardItemDTO: Decodable, Identifiable {
    let rank: Int
    let name: String
    let points: Int
    let isMe: Bool
    var id: Int { rank }
}

struct OrderLastWinDTO: Decodable {
    let weekKey: String
    let order: String
}

struct OrderStandingsData: Decodable {
    let available: Bool
    let weekKey: String?
    /// ISO8601 deadline when the current weekKey's Convergence settles
    /// (server-authoritative). Nil ⇒ no real close-window → the
    /// forward-urgency surfaces stay dark (çift karanlık; never a
    /// fabricated or stale countdown).
    let settlementAt: String?
    let orders: [OrderStandingDTO]?
    let me: OrderMeDTO?
    let feed: [OrderFeedItemDTO]?
    let vanguard: [OrderVanguardItemDTO]?
    let lastWin: OrderLastWinDTO?
    let crests: Int?
}

struct OrderStandingsResponse: Decodable { let data: OrderStandingsData }

final class OrdersService {
    static let shared = OrdersService()
    private let client = APIClient()
    private init() {}

    func getStandings(bearerToken: String) -> AnyPublisher<OrderStandingsResponse, APIError> {
        let endpoint = Endpoint(path: "/orders/standings", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
