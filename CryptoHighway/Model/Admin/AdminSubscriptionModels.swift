import Foundation

struct AdminSubscriptionPlan: Decodable, Identifiable {
    let id: String
    let name: String?
    let duration: String?
    let tierLevel: Int?
    let roleToAssignId: String?
    let storeProductId: String?
    let googleProductId: String?
    let appleProductId: String?
}

struct AdminSubscriptionPlanListResponse: Decodable {
    let data: [AdminSubscriptionPlan]
}

struct AdminSubscriptionPlanResponse: Decodable {
    let data: AdminSubscriptionPlan
}

struct CreateSubscriptionPlanRequest: Encodable {
    let name: String
    let storeProductId: String
    let duration: String
    let roleToAssignId: String
    let tierLevel: Int
}

struct AdminUserSubscription: Decodable, Identifiable {
    let id: String
    let userId: String?
    let subscriptionPlanId: String?
    let storeProductId: String?
    let platform: String?
    let status: String?
    let startsAt: String?
    let expiresAt: String?
    let cancelledAt: String?
    let isAutoRenewing: Bool?
    let createdAt: String?
    let updatedAt: String?
    let subscriptionPlan: AdminSubscriptionPlan?
    let user: AdminSubscriptionUser?
}

struct AdminSubscriptionUser: Decodable {
    let id: String
    let username: String?
    let email: String?
}

struct AdminUserSubscriptionListResponse: Decodable {
    let data: [AdminUserSubscription]
}

struct AdminUserSubscriptionResponse: Decodable {
    let data: AdminUserSubscription
}

struct CreateUserSubscriptionRequest: Encodable {
    let userId: String
    let subscriptionPlanId: String
    let storeProductId: String?
    let platform: String?
    let startsAt: String?
    let expiresAt: String?
    let isAutoRenewing: Bool?
}

struct UpdateUserSubscriptionRequest: Encodable {
    let status: String?
    let expiresAt: String?
    let isAutoRenewing: Bool?
    let cancelledAt: String?
}
