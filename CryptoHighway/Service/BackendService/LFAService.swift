//
//  LFAService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import Foundation
import Combine

struct SelectPassiveRequest: Encodable {
    let itemCode: String
}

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

final class LFAService {
    static let shared = LFAService()
    private let client = APIClient()
    private init (){}

    func getLFAItems(userId: String, bearerToken: String)-> AnyPublisher<GetLFAItemsResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/items/game/lfa", method: .GET)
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

    // MARK: - CryptoMarket Equipment
    func getCryptoEquippedItems(userId: String, bearerToken: String) -> AnyPublisher<EquippedItemsResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/items/equipped/crypto-market", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func getCryptoAvailableItems(userId: String, bearerToken: String) -> AnyPublisher<GameItemsResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/items/game/crypto-market", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func equipCryptoItem(userId: String, userItemId: String, slot: Int, bearerToken: String) -> AnyPublisher<EquipItemResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/items/equip", method: .POST)
        let body = EquipItemRequest(userItemId: userItemId, gameSlug: "crypto-market", slot: slot)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func unequipCryptoItem(userId: String, slot: Int, bearerToken: String) -> AnyPublisher<EmptyResponseBody, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/items/equip/crypto-market/\(slot)", method: .DELETE)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Badge (Legacy)
    func getBadgeStatus(bearerToken: String) -> AnyPublisher<BadgeStatusResponse, APIError> {
        let endpoint = Endpoint(path: "/lfa/badge", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - V3 Badge Slots
    func getAllBadgeSlots(bearerToken: String) -> AnyPublisher<AllBadgeSlotsResponse, APIError> {
        let endpoint = Endpoint(path: "/v3/badges", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func selectBadgePassive(slot: Int, itemCode: String, bearerToken: String) -> AnyPublisher<SingleBadgeSlotResponse, APIError> {
        let endpoint = Endpoint(path: "/v3/badges/\(slot)/passive", method: .POST)
        let body = SelectPassiveRequest(itemCode: itemCode)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
