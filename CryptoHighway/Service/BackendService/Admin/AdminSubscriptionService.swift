import Foundation
import Combine

final class AdminSubscriptionService {
    static let shared = AdminSubscriptionService()
    private let client = APIClient()
    private init() {}

    // MARK: - Plans
    func getPlans(bearerToken: String) -> AnyPublisher<AdminSubscriptionPlanListResponse, APIError> {
        let endpoint = Endpoint(path: "/subscriptions/plans", method: .GET, queryItems: [URLQueryItem(name: "limit", value: "100")])
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func createPlan(body: CreateSubscriptionPlanRequest, bearerToken: String) -> AnyPublisher<AdminSubscriptionPlanResponse, APIError> {
        let endpoint = Endpoint(path: "/subscriptions/plans", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - User Subscriptions
    func getUserSubscriptions(search: String? = nil, bearerToken: String) -> AnyPublisher<AdminUserSubscriptionListResponse, APIError> {
        var queryItems = [URLQueryItem(name: "limit", value: "100")]
        if let search, !search.isEmpty { queryItems.append(URLQueryItem(name: "search", value: search)) }
        let endpoint = Endpoint(path: "/subscriptions/users", method: .GET, queryItems: queryItems)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func createUserSubscription(body: CreateUserSubscriptionRequest, bearerToken: String) -> AnyPublisher<AdminUserSubscriptionResponse, APIError> {
        let endpoint = Endpoint(path: "/subscriptions/users", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func updateUserSubscription(id: String, body: UpdateUserSubscriptionRequest, bearerToken: String) -> AnyPublisher<AdminUserSubscriptionResponse, APIError> {
        let endpoint = Endpoint(path: "/subscriptions/users/\(id)", method: .PUT)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func cancelUserSubscription(id: String, bearerToken: String) -> AnyPublisher<AdminUserSubscriptionResponse, APIError> {
        let endpoint = Endpoint(path: "/subscriptions/users/\(id)/cancel", method: .POST)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
