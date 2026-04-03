import Foundation
import Combine

final class AdminRewardsService {
    static let shared = AdminRewardsService()
    private let client = APIClient()
    private init() {}

    func getRewardConfigs(bearerToken: String) -> AnyPublisher<AdminRewardConfigListResponse, APIError> {
        let endpoint = Endpoint(path: "/leaderboards/rewards/configs", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func createRewardConfig(body: CreateRewardConfigRequest, bearerToken: String) -> AnyPublisher<AdminRewardConfigResponse, APIError> {
        let endpoint = Endpoint(path: "/leaderboards/rewards/config", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func updateRewardConfig(id: String, body: UpdateRewardConfigRequest, bearerToken: String) -> AnyPublisher<AdminRewardConfigResponse, APIError> {
        let endpoint = Endpoint(path: "/leaderboards/rewards/config/\(id)", method: .PUT)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func getDistributions(bearerToken: String) -> AnyPublisher<AdminRewardDistributionListResponse, APIError> {
        let endpoint = Endpoint(path: "/leaderboards/rewards/distributions", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func distributeManual(body: ManualDistributionRequest, bearerToken: String) -> AnyPublisher<ManualDistributionResponse, APIError> {
        let endpoint = Endpoint(path: "/leaderboards/rewards/distribute-manual", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
