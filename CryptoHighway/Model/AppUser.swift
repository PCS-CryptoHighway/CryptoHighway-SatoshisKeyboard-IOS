import Foundation

struct AppUser: Decodable, Identifiable {
    let id: String
    let username: String
    let email: String
    let createdAt: Date
    let updatedAt: Date
    let lastLoginAt: Date
    let identities: Identities
    let provider: String
    let platform: String
    let avatarUrl: String
    let status: Status
    let isVerified: Bool

    struct Identities: Decodable {
        let email: [String]
    }

    enum Status: String, Decodable {
        case active = "ACTIVE"
        case inactive = "INACTIVE"
        case banned = "BANNED"
        // backend ileride farklı status döndürürse buraya eklenir
    }
}
