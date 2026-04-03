import Foundation
import Combine

final class AdminCaravanService {
    static let shared = AdminCaravanService()
    private let client = APIClient()
    private init() {}

    // MARK: - Store Products
    func getStoreProducts(bearerToken: String) -> AnyPublisher<AdminStoreProductListResponse, APIError> {
        let endpoint = Endpoint(path: "/store-products", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func createStoreProduct(body: CreateStoreProductRequest, bearerToken: String) -> AnyPublisher<AdminStoreProductResponse, APIError> {
        let endpoint = Endpoint(path: "/store-products", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func updateStoreProduct(id: String, body: UpdateStoreProductRequest, bearerToken: String) -> AnyPublisher<AdminStoreProductResponse, APIError> {
        let endpoint = Endpoint(path: "/store-products/\(id)", method: .PUT)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func deleteStoreProduct(id: String, bearerToken: String) -> AnyPublisher<EmptyResponseBody, APIError> {
        let endpoint = Endpoint(path: "/store-products/\(id)", method: .DELETE)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Top-Ups
    func getTopUps(cursor: String? = nil, bearerToken: String) -> AnyPublisher<AdminTopUpListResponse, APIError> {
        var queryItems = [URLQueryItem(name: "limit", value: "20")]
        if let cursor, !cursor.isEmpty { queryItems.append(URLQueryItem(name: "cursor", value: cursor)) }
        let endpoint = Endpoint(path: "/caravan/topups", method: .GET, queryItems: queryItems)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func createTopUp(body: CreateTopUpRequest, bearerToken: String) -> AnyPublisher<AdminTopUpResponse, APIError> {
        let endpoint = Endpoint(path: "/caravan/topups", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func updateTopUp(id: String, body: UpdateTopUpRequest, bearerToken: String) -> AnyPublisher<AdminTopUpResponse, APIError> {
        let endpoint = Endpoint(path: "/caravan/topups/\(id)", method: .PUT)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func deleteTopUp(id: String, bearerToken: String) -> AnyPublisher<EmptyResponseBody, APIError> {
        let endpoint = Endpoint(path: "/caravan/topups/\(id)", method: .DELETE)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Caravan Items
    func getCaravanItems(cursor: String? = nil, bearerToken: String) -> AnyPublisher<AdminCaravanItemListResponse, APIError> {
        var queryItems = [URLQueryItem(name: "limit", value: "20")]
        if let cursor, !cursor.isEmpty { queryItems.append(URLQueryItem(name: "cursor", value: cursor)) }
        let endpoint = Endpoint(path: "/caravan/items", method: .GET, queryItems: queryItems)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func createCaravanItem(body: CreateCaravanItemRequest, bearerToken: String) -> AnyPublisher<AdminCaravanItemResponse, APIError> {
        let endpoint = Endpoint(path: "/caravan/items", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func updateCaravanItem(id: String, body: UpdateCaravanItemRequest, bearerToken: String) -> AnyPublisher<AdminCaravanItemResponse, APIError> {
        let endpoint = Endpoint(path: "/caravan/items/\(id)", method: .PUT)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func deleteCaravanItem(id: String, bearerToken: String) -> AnyPublisher<EmptyResponseBody, APIError> {
        let endpoint = Endpoint(path: "/caravan/items/\(id)", method: .DELETE)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
