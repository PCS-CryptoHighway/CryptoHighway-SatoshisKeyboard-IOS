import Foundation

struct AdminNotificationCampaign: Decodable, Identifiable {
    let id: String
    let name: String?
    let type: String?
    let status: String?
    let scheduledAt: String?
    let cron: String?
    let tz: String?
    let includeTopics: [String]?
    let excludeTopics: [String]?
    let templateId: String?
    let titleOverride: String?
    let bodyOverride: String?
    let deepLink: String?
    let imageUrl: String?
    let createdAt: String?
    let updatedAt: String?
    let startedAt: String?
    let completedAt: String?
    let lastError: String?
}

struct AdminCampaignListResponse: Decodable {
    let data: [AdminNotificationCampaign]
    let cursor: String?
    let limit: Int?
}

struct AdminCampaignResponse: Decodable {
    let data: AdminNotificationCampaign
}

struct CreateCampaignRequest: Encodable {
    let name: String
    let type: String?
    let status: String?
    let scheduledAt: String?
    let templateId: String?
    let titleOverride: String?
    let bodyOverride: String?
    let deepLink: String?
    let imageUrl: String?
}

struct UpdateCampaignRequest: Encodable {
    let name: String?
    let type: String?
    let status: String?
    let scheduledAt: String?
}

struct AdminNotificationTemplate: Decodable, Identifiable {
    let id: String
    let key: String?
    let title: String?
    let body: String?
    let deepLink: String?
    let imageUrl: String?
    let createdAt: String?
    let updatedAt: String?
    let variants: [AdminTemplateVariant]?
}

struct AdminTemplateListResponse: Decodable {
    let data: [AdminNotificationTemplate]
    let cursor: String?
    let limit: Int?
}

struct AdminTemplateResponse: Decodable {
    let data: AdminNotificationTemplate
}

struct CreateTemplateRequest: Encodable {
    let key: String
    let title: String
    let body: String
    let deepLink: String?
    let imageUrl: String?
}

struct AdminTemplateVariant: Decodable, Identifiable {
    let id: String
    let templateId: String?
    let locale: String?
    let title: String?
    let body: String?
    let deepLink: String?
    let imageUrl: String?
}

struct AdminVariantListResponse: Decodable {
    let data: [AdminTemplateVariant]
    let cursor: String?
    let limit: Int?
}

struct CreateVariantRequest: Encodable {
    let locale: String
    let title: String
    let body: String
    let deepLink: String?
    let imageUrl: String?
}

struct AdminNotificationDelivery: Decodable, Identifiable {
    let id: String
    let campaignId: String?
    let userId: String?
    let title: String?
    let body: String?
    let deepLink: String?
    let status: String?
    let errorMessage: String?
    let queuedAt: String?
    let sentAt: String?
    let createdAt: String?
}

struct AdminDeliveryListResponse: Decodable {
    let data: [AdminNotificationDelivery]
    let cursor: String?
    let limit: Int?
}

struct ExecuteCampaignResponse: Decodable {
    let message: String?
}
