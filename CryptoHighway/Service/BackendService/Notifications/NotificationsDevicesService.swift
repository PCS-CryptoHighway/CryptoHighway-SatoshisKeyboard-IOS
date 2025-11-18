//
//  NotificationsDevicesService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.11.2025.
//

import Combine
import Foundation

struct NotificationsDevicesRequest: Encodable {
    let token: String
    let platform: String
    let locale: String
    let timezone: String
    let appVersion: String
}

struct NotificationsDevicesResponse: Decodable {
    let data: NotificationsDeviceData
}

final class NotificationsDevicesService {

    static let shared = NotificationsDevicesService()
    private let client = APIClient()
    private init() {}

    func createDeviceToken(
        bearerToken: String,
        fcmToken: String,
        locale: String,
        timezone: String,
        appVersion: String
    ) -> AnyPublisher<
        NotificationsDevicesResponse, Error
    > {
        let endpoint = Endpoint(
            path: "/notifications/devices/register",
            method: .POST
        )
        let body = NotificationsDevicesRequest(
            token: fcmToken,
            platform: "IOS",
            locale: locale,
            timezone: timezone,
            appVersion: appVersion
        )
        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
        .mapError { $0 as Error }
        .eraseToAnyPublisher()
    }
}
