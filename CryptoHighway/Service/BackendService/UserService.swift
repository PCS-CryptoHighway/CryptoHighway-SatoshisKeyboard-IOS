//
//  UserService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.09.2025.
//

import Foundation
import Combine

//MARK: Get User Wallet Request
struct GetUserWalletRequest: Encodable {}

//MARK: Get User Wallet Response
struct GetUserWalletResponse: Decodable {
    let data: UserWallet
}

//MARK: Get User Item Request
struct GetUserItemRequest: Encodable {}

//MARK: Get User Item Response
struct GetUserItemResponse: Decodable {
    let data: [UserItem]
    let limit: Int?
    let cursor: String?
}

//MARK: Get User Notifications Response
struct GetUserNotifications: Decodable {
    let data: [NotificationsData]
    let limit: Int?
    let cursor: String?
}



final class UserService {
    static let shared = UserService()
    private let client = APIClient()
    private init () {}
    
    //MARK: Get User Wallet
    func getUserWallet(userId: String, bearerToken: String)->AnyPublisher<GetUserWalletResponse,APIError>{
        let endpoint = Endpoint(path: "/users/\(userId)/wallet", method: .GET)
        return client.send(endpoint, body: Optional<GetUserWalletRequest>.none, additionalHeaders: ["Authorization" : "Bearer \(bearerToken)"])
    }
    
    func getUserItems(userId: String, bearerToken: String, limit: Int, cursor: String? = nil) -> AnyPublisher<GetUserItemResponse, APIError>{
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        
        let endpoint = Endpoint(path: "/users/\(userId)/items", method: .GET, queryItems: queryItems)
        
        return client.send(endpoint, body: Optional<GetUserItemRequest>.none, additionalHeaders: ["Authorization" : "Bearer \(bearerToken)"])
    }
    
    func getUserNotifications(userId: String, bearerToken: String, limit: Int, cursor: String? = nil) -> AnyPublisher<GetUserNotifications, APIError>{
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        let endpoint = Endpoint(path: "/users/\(userId)/notifications", method: .GET, queryItems: queryItems)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization" : "Bearer \(bearerToken)"])
    }
    
    //MARK: Delete Auth User
    func deleteAuthUser(id: String, bearerToken: String)-> AnyPublisher<EmptyResponseBody, APIError>{
        let endpoint = Endpoint(path: "/users/\(id)", method: .DELETE)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization" : "Bearer \(bearerToken)"])
    }
}

