//
//  FriendsService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.10.2025.
//

import Combine
import Foundation

struct GetListFriendsRequest: Encodable {}

struct GetListFriendsResponse: Decodable {
    let data: [Friend]
    let cursor: String?
    let limit: Int?
}

struct GetRequestListFriendsResponse: Decodable {
    let data: [Friend]
    let cursor: String?
    let limit: Int?
}

struct AcceptFriendResponse: Decodable {
    let data: FriendRequest
    
    struct FriendRequest: Decodable, Identifiable {
        let id: String
        let requesterId: String
        let addresseeId: String
        let status: String
        let actedAt: String
        let actedId: String
        let createdAt: String
        let updatedAt : String
    }
}

/// `POST /friends/requests` gövdesi — sunucu **kullanıcı adı** bekliyor, id değil
/// (`friend.service § createFriendRequest` → `getUserByUsername`).
struct CreateFriendRequestBody: Encodable {
    let username: String
}

struct CreateFriendRequestResponse: Decodable {
    let data: Created

    struct Created: Decodable {
        let id: String
        let requesterId: String
        let addresseeId: String
        let status: String
    }
}

final class FriendsService {
    static let shared = FriendsService()
    private let client = APIClient()
    private init() {}

    // ─────────────────────────────────────────────────────────────────────
    // 🔴 EKSİK OLAN TEK UÇ BUYDU — ve eksikliği MÜHÜRDE yazılıydı.
    //
    // `FeatureGate.friendsSurfaceEnabled` şunu diyordu: *"`POST /friends/
    // requests` sunucuda çalışıyor ama iOS'ta çağıranı YOK → kimse istek
    // gönderemez → kimse alamaz → liste YAPISAL OLARAK asla dolamaz."*
    //
    // Yani 247 satırlık arkadaş ekranı, 4 servis ucu ve tam bir ViewModel
    // vardı; hepsi **asla dolmayacak bir listeyi** besliyordu. Eksik olan
    // bir özellik değil, zincirin **ilk halkasıydı**.
    //
    // ⚠ Sunucu `username` bekliyor (id değil): oyuncu birbirini kullanıcı
    // adıyla tanır, uuid'yle değil.
    // ─────────────────────────────────────────────────────────────────────
    func sendFriendRequest(username: String, bearerToken: String)
        -> AnyPublisher<CreateFriendRequestResponse, APIError>
    {
        let endpoint = Endpoint(path: "/friends/requests", method: .POST)
        return client.send(
            endpoint,
            body: CreateFriendRequestBody(username: username),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    //MARK: Get List Friend
    func getListFriend(limit: Int, cursor: String?, bearerToken: String)
        -> AnyPublisher<GetListFriendsResponse, APIError>
    {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }

        let endpoint = Endpoint(
            path: "/friends",
            method: .GET,
            queryItems: queryItems
        )

        return client.send(
            endpoint,
            body: Optional<GetListFriendsRequest>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )

    }

    func getRequestListFriend(limit: Int, cursor: String?, bearerToken: String)
        -> AnyPublisher<GetRequestListFriendsResponse, APIError>
    {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "query", value: "status==PENDING")
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        let endpoint = Endpoint(
            path: "/friends/requests",
            method: .GET,
            queryItems: queryItems
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
    
    func acceptFriendRequest(id: String, bearerToken: String)->AnyPublisher<AcceptFriendResponse, APIError>{
        let endpoint = Endpoint(path: "/friends/requests/\(id)/accept", method: .POST)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    func rejectFriendRequest(id: String, bearerToken: String)->AnyPublisher<AcceptFriendResponse, APIError>{
        let endpoint = Endpoint(path: "/friends/requests/\(id)/reject", method: .POST)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
