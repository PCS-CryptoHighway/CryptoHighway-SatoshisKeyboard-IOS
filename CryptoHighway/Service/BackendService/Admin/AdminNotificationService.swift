import Foundation
import Combine

final class AdminNotificationService {
    static let shared = AdminNotificationService()
    private let client = APIClient()
    private init() {}

    // MARK: - Campaigns
    func getCampaigns(bearerToken: String) -> AnyPublisher<AdminCampaignListResponse, APIError> {
        let endpoint = Endpoint(path: "/notifications/campaigns", method: .GET, queryItems: [URLQueryItem(name: "limit", value: "100")])
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func getCampaign(id: String, bearerToken: String) -> AnyPublisher<AdminCampaignResponse, APIError> {
        let endpoint = Endpoint(path: "/notifications/campaigns/\(id)", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func createCampaign(body: CreateCampaignRequest, bearerToken: String) -> AnyPublisher<AdminCampaignResponse, APIError> {
        let endpoint = Endpoint(path: "/notifications/campaigns", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func updateCampaign(id: String, body: UpdateCampaignRequest, bearerToken: String) -> AnyPublisher<AdminCampaignResponse, APIError> {
        let endpoint = Endpoint(path: "/notifications/campaigns/\(id)", method: .PUT)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func executeCampaign(id: String, bearerToken: String) -> AnyPublisher<ExecuteCampaignResponse, APIError> {
        let endpoint = Endpoint(path: "/notifications/campaigns/\(id)/execute", method: .POST)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Templates
    func getTemplates(bearerToken: String) -> AnyPublisher<AdminTemplateListResponse, APIError> {
        let endpoint = Endpoint(path: "/notifications/templates", method: .GET, queryItems: [URLQueryItem(name: "limit", value: "100")])
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func createTemplate(body: CreateTemplateRequest, bearerToken: String) -> AnyPublisher<AdminTemplateResponse, APIError> {
        let endpoint = Endpoint(path: "/notifications/templates", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Variants
    func createVariant(templateId: String, body: CreateVariantRequest, bearerToken: String) -> AnyPublisher<AdminTemplateResponse, APIError> {
        let endpoint = Endpoint(path: "/notifications/templates/\(templateId)/variants", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    // MARK: - Deliveries
    func getDeliveries(bearerToken: String) -> AnyPublisher<AdminDeliveryListResponse, APIError> {
        let endpoint = Endpoint(path: "/notifications/deliveries", method: .GET, queryItems: [URLQueryItem(name: "limit", value: "100")])
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
