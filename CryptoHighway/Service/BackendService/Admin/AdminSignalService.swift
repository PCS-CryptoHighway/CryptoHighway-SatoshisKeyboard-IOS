import Foundation
import Combine

final class AdminSignalService {
    static let shared = AdminSignalService()
    private let client = APIClient()
    private init() {}

    func getCurrentSignal(bearerToken: String) -> AnyPublisher<AdminSignalResponse, APIError> {
        let endpoint = Endpoint(path: "/signals/current", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func createSignal(body: AdminCreateSignalRequest, bearerToken: String) -> AnyPublisher<AdminSignalResponse, APIError> {
        let endpoint = Endpoint(path: "/signals", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func updateCurrentSignal(body: AdminUpdateSignalRequest, bearerToken: String) -> AnyPublisher<AdminSignalResponse, APIError> {
        let endpoint = Endpoint(path: "/signals/current", method: .PATCH)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func getSignalHistory(limit: Int = 20, cursor: String? = nil, bearerToken: String) -> AnyPublisher<AdminSignalHistoryResponse, APIError> {
        var queryItems = [URLQueryItem(name: "limit", value: String(limit))]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        let endpoint = Endpoint(path: "/signals/history", method: .GET, queryItems: queryItems)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
