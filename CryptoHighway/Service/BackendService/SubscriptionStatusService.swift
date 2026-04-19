//
//  SubscriptionStatusService.swift
//  CryptoHighway
//

import Foundation
import Combine

// MARK: - Models

struct ActiveSubscriptionResponse: Decodable {
    let data: ActiveSubscription?
}

struct ActiveSubscription: Codable, Identifiable {
    let id: String
    let status: String
    let startsAt: String?
    let expiresAt: String?
    let isAutoRenewing: Bool
    let subscriptionPlan: SubscriptionPlanInfo?

    struct SubscriptionPlanInfo: Codable {
        let id: String
        let name: String?
        let tier: String?
    }

    var tierName: String {
        subscriptionPlan?.name ?? subscriptionPlan?.tier ?? "Premium"
    }

    var expiryDate: Date? {
        guard let expiresAt else { return nil }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: expiresAt)
    }

    var isActive: Bool {
        status == "ACTIVE"
    }
}

// MARK: - Service

final class SubscriptionStatusService {
    static let shared = SubscriptionStatusService()
    private let client = APIClient()
    private init() {}

    /// GET /subscriptions/active
    func getActiveSubscription(bearerToken: String) -> AnyPublisher<ActiveSubscriptionResponse, APIError> {
        let endpoint = Endpoint(path: "/subscriptions/active", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
