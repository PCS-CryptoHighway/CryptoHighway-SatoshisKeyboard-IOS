import Foundation

// MARK: - Store Products
struct AdminStoreProduct: Decodable, Identifiable {
    let id: String
    let internalId: String?
    let googleProductId: String?
    let appleProductId: String?
    let productType: String?
    let managementName: String?
    let status: String?
    let priceTier: String?
    let defaultPrice: Double?
    let defaultPriceCurrency: String?
}

struct AdminStoreProductListResponse: Decodable {
    let data: [AdminStoreProduct]
}

struct AdminStoreProductResponse: Decodable {
    let data: AdminStoreProduct
}

struct CreateStoreProductRequest: Encodable {
    let internalId: String
    let googleProductId: String
    let appleProductId: String
    let productType: String
    let managementName: String
    let status: String
    let priceTier: String
}

struct UpdateStoreProductRequest: Encodable {
    let googleProductId: String?
    let appleProductId: String?
    let productType: String?
    let managementName: String?
    let status: String?
    let priceTier: String?
}

// MARK: - Top-Ups
struct AdminTopUp: Decodable, Identifiable {
    let id: String
    let storeProductId: String?
    let currency: String?
    let amount: String?
    let googleProductId: String?
    let appleProductId: String?
    let defaultPrice: String?
    let defaultPriceCurrency: String?
    let createdAt: String?
    let updatedAt: String?
}

struct AdminTopUpListResponse: Decodable {
    let data: [AdminTopUp]
    let cursor: String?
    let limit: Int?
}

struct AdminTopUpResponse: Decodable {
    let data: AdminTopUp
}

struct CreateTopUpRequest: Encodable {
    let storeProductId: String
    let currency: String
    let amount: String
}

struct UpdateTopUpRequest: Encodable {
    let currency: String?
    let amount: String?
}

// MARK: - Caravan Items
struct AdminCaravanItem: Decodable, Identifiable {
    let id: String
    let itemId: String?
    let name: String?
    let imageUrl: String?
    let startsAt: String?
    let endsAt: String?
    let defaultPrice: String?
    let defaultPriceCurrency: String?
    let googleProductId: String?
    let appleProductId: String?
    let status: String?
    let storeProductId: String?
    let createdAt: String?
    let updatedAt: String?
}

struct AdminCaravanItemListResponse: Decodable {
    let data: [AdminCaravanItem]
    let cursor: String?
    let limit: Int?
}

struct AdminCaravanItemResponse: Decodable {
    let data: AdminCaravanItem
}

struct CreateCaravanItemRequest: Encodable {
    let storeProductId: String
    let itemId: String
    let startsAt: String
    let endsAt: String
}

struct UpdateCaravanItemRequest: Encodable {
    let status: String?
    let startsAt: String?
    let endsAt: String?
}
