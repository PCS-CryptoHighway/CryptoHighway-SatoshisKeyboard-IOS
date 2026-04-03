import Foundation
import Combine

final class AdminUsersService {
    static let shared = AdminUsersService()
    private let client = APIClient()
    private init() {}

    func getUsers(search: String? = nil, limit: Int = 20, cursor: String? = nil, bearerToken: String) -> AnyPublisher<AdminUserListResponse, APIError> {
        var queryItems = [URLQueryItem(name: "limit", value: String(limit))]
        if let search, !search.isEmpty { queryItems.append(URLQueryItem(name: "search", value: search)) }
        if let cursor, !cursor.isEmpty { queryItems.append(URLQueryItem(name: "cursor", value: cursor)) }
        let endpoint = Endpoint(path: "/users", method: .GET, queryItems: queryItems)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func getUser(id: String, bearerToken: String) -> AnyPublisher<AdminUserDetailResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(id)", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
