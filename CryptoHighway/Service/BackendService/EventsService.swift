//
//  EventsService.swift
//  CryptoHighway
//
//  FAZ-4 — Live Events (LiveOps turnuva/etkinlik) okuma+enroll katmanı.
//  GET  /events/calendar          → { available, now?, soon?, past? }
//  GET  /events/:code             → event detay + rank + rewardConfig
//  POST /events/:code/enroll      → { enrolled }
//  GET  /events/:code/leaderboard → { entries, me }
//
//  Görünürlük + skor + settlement TAMAMEN server-authoritative. İstemci yalnız
//  okur ve enroll tetikler. available:false → ekran ve giriş noktaları görünmez.
//

import Combine
import Foundation

struct EventItemDTO: Decodable, Identifiable {
    let itemCode: String
    let quantity: Int
    let level: Int?
    var id: String { "\(itemCode)-\(level ?? 0)" }
}

struct EventSummaryDTO: Decodable, Identifiable {
    let code: String
    let title: String
    let theme: String?
    let type: String
    let status: String
    let startsAt: String
    let endsAt: String
    let hasScore: Bool
    let enrolled: Bool
    let score: Int
    var id: String { code }
}

struct EventCalendarData: Decodable {
    let available: Bool
    let now: [EventSummaryDTO]?
    let soon: [EventSummaryDTO]?
    let past: [EventSummaryDTO]?
}

struct EventCalendarResponse: Decodable { let data: EventCalendarData }

struct EventRewardTierDTO: Decodable, Identifiable {
    let rankStart: Int
    let rankEnd: Int
    let gold: Int?
    let items: [EventItemDTO]?
    var id: String { "\(rankStart)-\(rankEnd)" }
}

/// Event-tagged Caravan pack (satın alınabilir; mevcut ITEM IAP yolu).
struct EventPackDTO: Decodable, Identifiable {
    let caravanItemId: String
    let name: String
    let imageUrl: String?
    let appleProductId: String
    let priceUsd: String?
    let priceCurrency: String?
    var id: String { caravanItemId }
}

struct EventDetailData: Decodable {
    let code: String
    let title: String
    let theme: String?
    let type: String
    let status: String
    let startsAt: String
    let endsAt: String
    let hasScore: Bool
    let enrolled: Bool
    let score: Int
    let goalTarget: Int?
    let rewardConfig: [EventRewardTierDTO]
    let rank: Int?
    let packs: [EventPackDTO]?
}

struct EventDetailResponse: Decodable { let data: EventDetailData }

struct EventEnrollData: Decodable { let enrolled: Bool }
struct EventEnrollResponse: Decodable { let data: EventEnrollData }

struct EventLeaderboardEntryDTO: Decodable, Identifiable {
    let rank: Int
    let userId: String
    let name: String
    let avatarUrl: String?
    let score: Int
    let isMe: Bool
    var id: String { userId }
}

struct EventLeaderboardMe: Decodable {
    let rank: Int
    let score: Int
}

struct EventLeaderboardData: Decodable {
    let entries: [EventLeaderboardEntryDTO]
    let me: EventLeaderboardMe?
}

struct EventLeaderboardResponse: Decodable { let data: EventLeaderboardData }

final class EventsService {
    static let shared = EventsService()
    private let client = APIClient()
    private init() {}

    func getCalendar(bearerToken: String) -> AnyPublisher<EventCalendarResponse, APIError> {
        let endpoint = Endpoint(path: "/events/calendar", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func getDetail(code: String, bearerToken: String) -> AnyPublisher<EventDetailResponse, APIError> {
        let endpoint = Endpoint(path: "/events/\(code)", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func enroll(code: String, bearerToken: String) -> AnyPublisher<EventEnrollResponse, APIError> {
        let endpoint = Endpoint(path: "/events/\(code)/enroll", method: .POST)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func getLeaderboard(code: String, bearerToken: String) -> AnyPublisher<EventLeaderboardResponse, APIError> {
        let endpoint = Endpoint(path: "/events/\(code)/leaderboard", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
