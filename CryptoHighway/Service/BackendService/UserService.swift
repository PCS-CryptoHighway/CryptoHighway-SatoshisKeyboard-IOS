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

//MARK: Get Unread Notification Count Response
struct GetUnreadNotificationCountResponse: Decodable {
    let data: UnreadNotificationData
    
    struct UnreadNotificationData: Decodable {
        let count: Int
    }
}

//MARK: Read All User Notification
struct ReadAllUserNotificationResponse: Decodable {
    let count: Int
    let success: Bool
}

//MARK: Read User Notification
struct ReadUserNotificationResponse: Decodable {
    let success: Bool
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
    
    //MARK: Get Unread Notification Count
    func getUnreadNotificationCount(userId: String, bearerToken: String) -> AnyPublisher<GetUnreadNotificationCountResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/notifications/unread-count", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization" : "Bearer \(bearerToken)"])
    }
    
    //MARK: Read All User Notification
    func readAllUserNotification(userId: String, bearerToken: String) -> AnyPublisher<ReadAllUserNotificationResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/notifications/read", method: .POST)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization" : "Bearer \(bearerToken)"])
    }
    
    //MARK: Read User Notification
    func readUserNotification(userId: String, id: String, bearerToken: String) -> AnyPublisher<ReadUserNotificationResponse, APIError> {
        let endpoint = Endpoint(path: "/users/\(userId)/notifications/\(id)/read", method: .POST)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization" : "Bearer \(bearerToken)"])
    }
}

