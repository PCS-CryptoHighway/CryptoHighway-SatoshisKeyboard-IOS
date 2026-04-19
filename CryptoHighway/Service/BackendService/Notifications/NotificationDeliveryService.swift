//
//  NotificationDeliveryService.swift
//  CryptoHighway
//
//  DELETE /notifications/deliveries — delete all user notifications
//

import Combine
import Foundation

struct DeleteAllNotificationsResponse: Decodable {
    let data: DeletedCountData?
}

struct DeletedCountData: Decodable {
    let count: Int?
}

final class NotificationDeliveryService {
    static let shared = NotificationDeliveryService()
    private let client = APIClient()
    private init() {}

    /// Delete all notifications for the current user
    func deleteAllNotifications(
        bearerToken: String
    ) -> AnyPublisher<DeleteAllNotificationsResponse, APIError> {
        let endpoint = Endpoint(path: "/notifications/deliveries", method: .DELETE)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
