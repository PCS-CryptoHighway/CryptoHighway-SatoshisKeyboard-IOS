import Foundation

struct AdminGame: Decodable, Identifiable {
    let id: String
    let name: String
    let slug: String?
    let description: String?
    let status: String?
    let icon: String?
    let gameCode: String?
    let createdAt: String?
    let updatedAt: String?
}

struct AdminGameListResponse: Decodable {
    let data: [AdminGame]
}

struct AdminGameResponse: Decodable {
    let data: AdminGame
}

struct CreateGameRequest: Encodable {
    let name: String
    let description: String
    let status: String
    let icon: String
    let gameCode: String
}

struct UpdateGameRequest: Encodable {
    let name: String?
    let description: String?
    let status: String?
    let icon: String?
    let gameCode: String?
}
