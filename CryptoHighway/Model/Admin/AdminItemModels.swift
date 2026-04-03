import Foundation

struct AdminItem: Decodable, Identifiable {
    let id: String
    let name: String
    let description: String?
    let status: String?
    let imageUrl: String?
    let itemCode: String?
    let gameId: String?
    let categoryId: String?
    let consumable: Bool?
    let createdAt: String?
    let updatedAt: String?
}

struct AdminItemListResponse: Decodable {
    let data: [AdminItem]
}

struct AdminItemResponse: Decodable {
    let data: AdminItem
}

struct CreateAdminItemRequest: Encodable {
    let name: String
    let description: String
    let status: String
    let imageUrl: String
    let itemCode: String
    let gameId: String?
    let categoryId: String?
    let consumable: Bool?
}

struct UpdateAdminItemRequest: Encodable {
    let name: String?
    let description: String?
    let status: String?
    let imageUrl: String?
    let gameId: String?
    let categoryId: String?
    let consumable: Bool?
}

// MARK: - Categories
struct AdminCategory: Decodable, Identifiable {
    let id: String
    let name: String
    let gameId: String?
    let createdAt: String?
    let updatedAt: String?
}

struct AdminCategoryListResponse: Decodable {
    let data: [AdminCategory]
}

struct AdminCategoryResponse: Decodable {
    let data: AdminCategory
}

struct CreateCategoryRequest: Encodable {
    let name: String
}

struct UpdateCategoryRequest: Encodable {
    let name: String?
}
