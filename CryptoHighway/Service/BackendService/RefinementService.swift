//
//  RefinementService.swift
//  CryptoHighway
//
//  Quantum Forge API service
//

import Foundation
import Combine

final class RefinementService {
    static let shared = RefinementService()
    private let client = APIClient()
    private init() {}

    // MARK: - Preview (item secildiginde)

    func getPreview(userItemId: String, bearerToken: String) -> AnyPublisher<RefinementPreviewResponse, APIError> {
        let endpoint = Endpoint(path: "/refinement/preview/\(userItemId)", method: .GET)
        let publisher: AnyPublisher<RefinementPreviewWrapper, APIError> = client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    // MARK: - Refinable Items

    func getRefinableItems(userId: String, bearerToken: String) -> AnyPublisher<RefinableItemsResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/items/refinable", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Sacrifice Candidates

    func getSacrificeCandidates(userItemId: String, bearerToken: String) -> AnyPublisher<SacrificeCandidatesResponse, APIError> {
        let endpoint = Endpoint(path: "/refinement/sacrifice-candidates/\(userItemId)", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Scroll Inventory

    func getScrollInventory(userId: String, bearerToken: String) -> AnyPublisher<ScrollInventoryResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/items/scrolls", method: .GET)
        let publisher: AnyPublisher<ScrollInventoryWrapper, APIError> = client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    // MARK: - Refine (FORGE butonu)

    func refine(body: RefinementRequest, bearerToken: String) -> AnyPublisher<RefinementResultResponse, APIError> {
        let endpoint = Endpoint(path: "/refinement/refine", method: .POST)
        let publisher: AnyPublisher<RefinementResultWrapper, APIError> = client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
        return publisher.map(\.data).eraseToAnyPublisher()
    }
}
