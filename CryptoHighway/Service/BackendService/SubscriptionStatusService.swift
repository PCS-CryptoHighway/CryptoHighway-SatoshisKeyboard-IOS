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
    let originalTransactionId: String?
    let subscriptionPlan: SubscriptionPlanInfo?

    struct SubscriptionPlanInfo: Codable {
        let id: String
        let name: String?
        let tierLevel: Int?
    }

    var tierName: String {
        subscriptionPlan?.name ?? "Premium"
    }

    /// Paid IAP yerine early adopter grant ise backend originalTransactionId'yi null bırakır.
    var isEarlyAdopterGrant: Bool {
        originalTransactionId == nil
    }

    /// Aktif tier seviyesi — 0=yok, 1=basic, 2=premium, 3=pro, 4=ultimate.
    var tierLevel: Int {
        subscriptionPlan?.tierLevel ?? 0
    }

    var expiryDate: Date? {
        guard let expiresAt else { return nil }
        // Fractional-second'lı VE düz format ikisini de dene — server fraksiyonel
        // saniyeyi garanti etmiyor; yalnız fractional denenirse ödeme yapan
        // abonenin 'Expires' satırı sessizce kaybolurdu (kardeş parser deseni:
        // PatronTenureBadge.parseISO / HighwayPass.remainingText).
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = f.date(from: expiresAt) { return d }
        f.formatOptions = [.withInternetDateTime]
        return f.date(from: expiresAt)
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
