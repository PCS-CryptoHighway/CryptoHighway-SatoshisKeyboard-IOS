import Foundation
import Combine

final class AdminCatalogService {
    static let shared = AdminCatalogService()
    private let client = APIClient()
    private init() {}

    // MARK: - Games
    func getGames(bearerToken: String) -> AnyPublisher<AdminGameListResponse, APIError> {
        let endpoint = Endpoint(path: "/games", method: .GET, queryItems: [URLQueryItem(name: "limit", value: "100")])
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func createGame(body: CreateGameRequest, bearerToken: String) -> AnyPublisher<AdminGameResponse, APIError> {
        let endpoint = Endpoint(path: "/games", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func updateGame(id: String, body: UpdateGameRequest, bearerToken: String) -> AnyPublisher<AdminGameResponse, APIError> {
        let endpoint = Endpoint(path: "/games/\(id)", method: .PUT)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func deleteGame(id: String, bearerToken: String) -> AnyPublisher<EmptyResponseBody, APIError> {
        let endpoint = Endpoint(path: "/games/\(id)", method: .DELETE)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Items
    func getItems(bearerToken: String) -> AnyPublisher<AdminItemListResponse, APIError> {
        let endpoint = Endpoint(path: "/items", method: .GET, queryItems: [URLQueryItem(name: "size", value: "100")])
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func createItem(body: CreateAdminItemRequest, bearerToken: String) -> AnyPublisher<AdminItemResponse, APIError> {
        let endpoint = Endpoint(path: "/items", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func updateItem(id: String, body: UpdateAdminItemRequest, bearerToken: String) -> AnyPublisher<AdminItemResponse, APIError> {
        let endpoint = Endpoint(path: "/items/\(id)", method: .PUT)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func deleteItem(id: String, bearerToken: String) -> AnyPublisher<EmptyResponseBody, APIError> {
        let endpoint = Endpoint(path: "/items/\(id)", method: .DELETE)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Categories
    func getCategories(bearerToken: String) -> AnyPublisher<AdminCategoryListResponse, APIError> {
        let endpoint = Endpoint(path: "/categories", method: .GET, queryItems: [URLQueryItem(name: "size", value: "100")])
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func createCategory(body: CreateCategoryRequest, bearerToken: String) -> AnyPublisher<AdminCategoryResponse, APIError> {
        let endpoint = Endpoint(path: "/categories", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func updateCategory(id: String, body: UpdateCategoryRequest, bearerToken: String) -> AnyPublisher<AdminCategoryResponse, APIError> {
        let endpoint = Endpoint(path: "/categories/\(id)", method: .PUT)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func deleteCategory(id: String, bearerToken: String) -> AnyPublisher<EmptyResponseBody, APIError> {
        let endpoint = Endpoint(path: "/categories/\(id)", method: .DELETE)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
