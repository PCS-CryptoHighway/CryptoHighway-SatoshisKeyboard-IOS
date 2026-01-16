//
//  NotificationsPreferencesService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.01.2026.
//

import Foundation
import Combine

//MARK: Notifications Preferences Request
struct NotificationsPreferencesRequest: Encodable {
    let pushEnabled: Bool
    let locale: String
    let timezone: String
    let allowedTopics: [String]
}

//MARK: Notifications Preferences Response
struct NotificationsPreferencesResponse: Decodable {
    let data: NotificationsPreferencesData
}

final class NotificationsPreferencesService {
    
    static let shared = NotificationsPreferencesService()
    private let client = APIClient()
    private init() {}
    
    //MARK: Create Or Update Notifications Preference
    func createOrUpdateNotificationsPreferences(pushEnabled: Bool, locale: String, timezone: String, allowedTopics: [String], bearerToken: String) -> AnyPublisher<NotificationsPreferencesResponse, APIError> {
        let endpoint = Endpoint(path: "/notifications/preferences", method: .POST)
        let body = NotificationsPreferencesRequest(pushEnabled: pushEnabled, locale: locale, timezone: timezone, allowedTopics: allowedTopics)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    //MARK: Get User Notifications Preferences
    func getUserNotificationsPreferences(bearerToken: String) -> AnyPublisher<NotificationsPreferencesResponse, APIError> {
        let endpoint = Endpoint(path: "/notifications/preferences", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
