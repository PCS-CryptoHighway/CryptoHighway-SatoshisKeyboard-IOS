//
//  ShowcaseService.swift
//  CryptoHighway
//

import Foundation
import Combine

// MARK: - Models

struct ShowcaseResponse: Decodable {
    let badge: ShowcaseBadge?
    let items: [ShowcaseItem]

    struct ShowcaseBadge: Codable {
        let setComplete: Bool?
    }
}

struct ShowcaseItem: Codable, Identifiable {
    let id: String
    let itemId: String?
    let quantity: Int?
    let level: Int?
    let name: String
    let imageUrl: String
}

struct UpdateShowcaseRequest: Encodable {
    let itemIds: [String]
}

// MARK: - Service

final class ShowcaseService {
    static let shared = ShowcaseService()
    private let client = APIClient()
    private init() {}

    /// GET /showcase
    func getShowcase(bearerToken: String) -> AnyPublisher<ShowcaseResponse, APIError> {
        let endpoint = Endpoint(path: "/showcase", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    /// POST /showcase
    func updateShowcase(itemIds: [String], bearerToken: String) -> AnyPublisher<ShowcaseResponse, APIError> {
        let endpoint = Endpoint(path: "/showcase", method: .POST)
        let body = UpdateShowcaseRequest(itemIds: itemIds)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
