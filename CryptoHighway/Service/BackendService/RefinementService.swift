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
    // Backend endpoint: GET /refinement/refinable-items (auth header → userId).
    // Eski yol /users/{id}/items/refinable backend'de yoktu — iOS .catch
    // fallback'iyle TÜM user item'larını gösteriyordu (Gold/scrolls/master
    // dahil). Backend artık ITEM_BLUEPRINTS keys'ini filtreleyip dönüyor.

    func getRefinableItems(userId: String, bearerToken: String) -> AnyPublisher<RefinableItemsResponse, APIError> {
        let endpoint = Endpoint(path: "/refinement/refinable-items", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Sacrifice Candidates
    // Backend GET /refinement/sacrifice-candidates/:userItemId — same itemId
    // sacrifice eligibility'sini (Standard exact level / Paragon+ tier-floor
    // veya same level) backend kuralında filtreler. Eski iOS fallback yanlış
    // level'da sacrifice gösteriyordu.

    func getSacrificeCandidates(userItemId: String, bearerToken: String) -> AnyPublisher<SacrificeCandidatesResponse, APIError> {
        let endpoint = Endpoint(path: "/refinement/sacrifice-candidates/\(userItemId)", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Scroll Inventory
    // Backend GET /refinement/scrolls (auth header → userId). Copy + Boost
    // scroll counts. Eski iOS fallback "boost"/"copy" string match yapıyordu
    // — fragile, bazı item isimlerinde yanlış sonuç.

    func getScrollInventory(userId: String, bearerToken: String) -> AnyPublisher<ScrollInventoryResponse, APIError> {
        let endpoint = Endpoint(path: "/refinement/scrolls", method: .GET)
        let publisher: AnyPublisher<ScrollInventoryWrapper, APIError> = client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    // MARK: - RefineMaster Check
    // Backend GET /refinement/refine-master-check/:userItemId — pre-submit
    // gate check (RefineMaster level >= target.level). canForge artık bu
    // değeri okuyup butonu disable edebilir + "RefineMaster +N required"
    // hint gösterebilir.

    func getRefineMasterCheck(userItemId: String, bearerToken: String) -> AnyPublisher<RefineFireCheckResponse, APIError> {
        let endpoint = Endpoint(path: "/refinement/refine-master-check/\(userItemId)", method: .GET)
        struct Wrapper: Decodable { let data: RefineFireCheckResponse }
        let publisher: AnyPublisher<Wrapper, APIError> = client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    // MARK: - Refine (FORGE butonu)

    func refine(body: RefinementRequest, bearerToken: String) -> AnyPublisher<RefinementResultResponse, APIError> {
        let endpoint = Endpoint(path: "/refinement/refine", method: .POST)
        let publisher: AnyPublisher<RefinementResultWrapper, APIError> = client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
        return publisher.map(\.data).eraseToAnyPublisher()
    }
}
