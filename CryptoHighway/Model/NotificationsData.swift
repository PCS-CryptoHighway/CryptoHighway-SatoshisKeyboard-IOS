//
//  NotificationsData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.11.2025.
//

import Foundation

struct NotificationsData: Decodable, Identifiable {
    let id: String
    let title: String
    let body: String
    let deepLink: String?
    let imageUrl: String?
    let sentAt: String
    let openedAt: String?
    let topic: String
}
