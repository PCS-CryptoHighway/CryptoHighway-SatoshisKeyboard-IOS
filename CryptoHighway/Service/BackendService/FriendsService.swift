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

final class FriendsService {
    static let shared = FriendsService()
    private let client = APIClient()
    private init() {}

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
