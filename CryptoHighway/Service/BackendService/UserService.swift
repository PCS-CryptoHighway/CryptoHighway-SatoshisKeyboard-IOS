//
//  UserService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.09.2025.
//

import Combine
import Foundation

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

struct GetUserSingleItemResponse: Decodable {
    let data: UserItem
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
    private init() {}

    //MARK: Get User Wallet
    func getUserWallet(userId: String, bearerToken: String) -> AnyPublisher<
        GetUserWalletResponse, APIError
    > {
        let endpoint = Endpoint(path: "/users/\(userId)/memory-core", method: .GET)
        return client.send(
            endpoint,
            body: Optional<GetUserWalletRequest>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func getUserItems(
            userId: String,
            itemId: String? = nil,
            bearerToken: String,
            limit: Int,
            cursor: String? = nil,
            /// 🔴 SAYFA SINIRINA BAĞLANMAYAN KALEM SORGUSU (2026-09-13).
            /// Sunucu `?query=alan.yol==deger` biçimini zaten destekliyor
            /// (`filter-parser.ts` · `singleQueryStringSchema`). Kalıcı
            /// chrome'un para okuması ilk sayfada ARAMAKLA değil SORMAKLA
            /// yapılır. Kanıt: tests/item/gold-cipi-nobeti.test.ts (5/5).
            itemCode: String? = nil
        ) -> AnyPublisher<GetUserItemResponse, APIError> {
            
            // 1. QUERY PARAMS (Ortak)
            var queryItems: [URLQueryItem] = [
                URLQueryItem(name: "limit", value: String(limit))
            ]
            if let kod = itemCode, !kod.isEmpty {
                queryItems.append(URLQueryItem(name: "query", value: "item.itemCode==\(kod)"))
            }
            if let cursor, !cursor.isEmpty {
                queryItems.append(URLQueryItem(name: "cursor", value: cursor))
            }
            
            // 2. ID VAR MI KONTROLÜ
            if let id = itemId, !id.isEmpty {
                // --- SENARYO 1: TEKİL ITEM (ID VAR) ---
                let endpoint = Endpoint(path: "/users/\(userId)/items/\(id)", method: .GET, queryItems: queryItems)
                
                // Dikkat: 'GetUserSingleItemResponse' olarak decode ediyoruz
                return client.send(endpoint, body: Optional<GetUserItemRequest>.none, additionalHeaders: ["Authorization" : "Bearer \(bearerToken)"])
                    .map { (singleResponse: GetUserSingleItemResponse) -> GetUserItemResponse in
                        // Gelen tekil veriyi, sanki liste cevabıymış gibi paketliyoruz.
                        // Cursor ve limit tekil işlemde nil olabilir.
                        return GetUserItemResponse(
                            data: [singleResponse.data], // Tek elemanlı diziye çevirdik
                            limit: nil,
                            cursor: nil
                        )
                    }
                    .eraseToAnyPublisher()
                
            } else {
                // --- SENARYO 2: LISTE (ID YOK) ---
                let endpoint = Endpoint(path: "/users/\(userId)/items", method: .GET, queryItems: queryItems)
                
                // Eski mantık aynen devam (Direkt liste response decode edilir)
                return client.send(endpoint, body: Optional<GetUserItemRequest>.none, additionalHeaders: ["Authorization" : "Bearer \(bearerToken)"])
            }
        }

    func getUserNotifications(
        userId: String,
        bearerToken: String,
        limit: Int,
        cursor: String? = nil
    ) -> AnyPublisher<GetUserNotifications, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        let endpoint = Endpoint(
            path: "/users/\(userId)/notifications",
            method: .GET,
            queryItems: queryItems
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    //MARK: Delete Auth User
    func deleteAuthUser(id: String, bearerToken: String) -> AnyPublisher<
        EmptyResponseBody, APIError
    > {
        let endpoint = Endpoint(path: "/users/\(id)", method: .DELETE)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    //MARK: Get Unread Notification Count
    func getUnreadNotificationCount(userId: String, bearerToken: String)
        -> AnyPublisher<GetUnreadNotificationCountResponse, APIError>
    {
        let endpoint = Endpoint(
            path: "/users/\(userId)/notifications/unread-count",
            method: .GET
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    //MARK: Read All User Notification
    func readAllUserNotification(userId: String, bearerToken: String)
        -> AnyPublisher<ReadAllUserNotificationResponse, APIError>
    {
        let endpoint = Endpoint(
            path: "/users/\(userId)/notifications/read",
            method: .POST
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    //MARK: Read User Notification
    func readUserNotification(userId: String, id: String, bearerToken: String)
        -> AnyPublisher<ReadUserNotificationResponse, APIError>
    {
        let endpoint = Endpoint(
            path: "/users/\(userId)/notifications/\(id)/read",
            method: .POST
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
