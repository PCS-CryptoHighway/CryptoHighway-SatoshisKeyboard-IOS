import Foundation

struct AdminUser: Decodable, Identifiable {
    let id: String
    let username: String?
    let email: String?
    let name: String?
    let avatarUrl: String?
    let status: String?
    let isVerified: Bool?
    let provider: String?
    let platform: String?
    let createdAt: String?
    let updatedAt: String?
    let lastLoginAt: String?
    let roles: [String]?
}

struct AdminUserListResponse: Decodable {
    let data: [AdminUser]
    let cursor: String?
    let limit: Int?
}

struct AdminUserDetailResponse: Decodable {
    let data: AdminUser
}
