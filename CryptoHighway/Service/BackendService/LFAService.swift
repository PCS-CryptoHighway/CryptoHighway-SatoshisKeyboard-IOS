//
//  LFAService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import Foundation
import Combine

struct LFAGameItem: Identifiable, Codable {
    let id: String
    let name: String
    let description: String
    let imageUrl: String
    let metadata: LFAMetadata?
}

struct LFAMetadata: Codable {
    let triggers: [LFATrigger]?
}

struct LFATrigger: Codable {
    let conditionType: String // Örn: "MODULO_CLICK"
    let conditionValue: Int
    let effects: [LFAEffect]
}

struct LFAEffect: Codable {
    let type: String // Örn: "INCREASE_CPS"
    let value: Double?
}

//MARK: Get LFA Items Response
struct GetLFAItemsResponse: Decodable {
    let data: [LFAGameItem]
}

//MARK: Combo Claims Request
struct ComboClaimsRequest: Encodable {
    let combo: Int
}

//MARK: Sumbit Score Request
struct SubmitScoreRequest: Encodable {
    let score: Int
    let mr: Double
}

struct GetUserStatsResponse: Decodable {
    let data: LFAStats
}

final class LFAService {
    static let shared = LFAService()
    private let client = APIClient()
    private init (){}
    
    func getLFAItems(userId: String, bearerToken: String)-> AnyPublisher<GetLFAItemsResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/items/game/lfa", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    func comboClaims(combo: Int, bearerToken: String) -> AnyPublisher<EmptyResponseBody, APIError>{
        let endpoint = Endpoint(path: "/lfa/claim", method: .POST)
        let body = ComboClaimsRequest(combo: combo)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    func submitScore(score: Int, mr: Double, bearerToken: String) -> AnyPublisher<EmptyResponseBody, APIError>{
        let endpoint = Endpoint(path: "/lfa/score", method: .POST)
        let body = SubmitScoreRequest(score: score, mr: mr)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    func getLfaUserStats(bearerToken: String) -> AnyPublisher<GetUserStatsResponse, APIError>{
        let endpoint = Endpoint(path: "/lfa/stats", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Equipment
    func getEquippedItems(userId: String, bearerToken: String) -> AnyPublisher<EquippedItemsResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/items/equipped/lfa", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func getAvailableGameItems(userId: String, bearerToken: String) -> AnyPublisher<GameItemsResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/items/game/lfa", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func equipItem(userId: String, userItemId: String, slot: Int, bearerToken: String) -> AnyPublisher<EquipItemResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/items/equip", method: .POST)
        let body = EquipItemRequest(userItemId: userItemId, gameSlug: "lfa", slot: slot)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func unequipItem(userId: String, slot: Int, bearerToken: String) -> AnyPublisher<EmptyResponseBody, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/items/equip/lfa/\(slot)", method: .DELETE)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Badge
    func getBadgeStatus(bearerToken: String) -> AnyPublisher<BadgeStatusResponse, APIError> {
        let endpoint = Endpoint(path: "/lfa/badge", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
