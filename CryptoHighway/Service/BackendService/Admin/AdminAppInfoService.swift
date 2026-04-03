import Foundation
import Combine

struct AdminAppInfoListResponse: Decodable {
    let data: [AppInfo]
}

struct CreateAppInfoRequest: Encodable {
    let platform: String
    let minVersion: String
    let currentVersion: String
}

struct UpdateAppInfoRequest: Encodable {
    let minVersion: String?
    let currentVersion: String?
}

final class AdminAppInfoService {
    static let shared = AdminAppInfoService()
    private let client = APIClient()
    private init() {}

    func getAllAppInfo(bearerToken: String) -> AnyPublisher<AdminAppInfoListResponse, APIError> {
        let endpoint = Endpoint(path: "/app-info", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func updateAppInfo(platform: String, body: UpdateAppInfoRequest, bearerToken: String) -> AnyPublisher<GetAppInfoResponse, APIError> {
        let endpoint = Endpoint(path: "/app-info/\(platform)", method: .PUT)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func createAppInfo(body: CreateAppInfoRequest, bearerToken: String) -> AnyPublisher<GetAppInfoResponse, APIError> {
        let endpoint = Endpoint(path: "/app-info", method: .POST)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
