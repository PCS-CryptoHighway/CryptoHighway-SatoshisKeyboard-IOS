//
//  FriendsService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.10.2025.
//

import Foundation
import Combine

struct GetListFriendsRequest: Encodable {}

struct GetListFriendsResponse: Decodable {
    let data: [Friend]
    let cursor: String?
    let limit: Int
}

final class FriendsService {
    static let shared = FriendsService()
    private let client = APIClient()
    private init () {}
    
    //MARK: Get List Friend
    func getListFriend(limit:Int, cursor: String?, bearerToken: String)-> AnyPublisher<GetListFriendsResponse, APIError>{
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        
        let endpoint = Endpoint(path: "/friends", method: .GET, queryItems: queryItems)

        return client.send(endpoint, body: Optional<GetListFriendsRequest>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
        
    }
}
