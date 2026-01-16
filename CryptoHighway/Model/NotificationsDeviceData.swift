//
//  NotificationsDeviceData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.11.2025.
//

import Foundation

struct NotificationsDeviceData: Decodable, Identifiable {
    let id: String
    let userId: String
    let token: String
    let platform: String
    let locale: String
    let timezone: String
    let appVersion: String
    let enabled: Bool
    let revokedAt: String?
    let lastSeenAt: String?
    let createdAt: String?
    let updatedAt: String?
}

struct NotificationsPreferencesData: Decodable, Equatable {
    let userId: String
    let pushEnabled: Bool
    let locale: String
    let timezone: String
    let allowedTopics: [String]
}
