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

    /// Cihaz token'ını sunucuda İPTAL eder (DELETE /notifications/devices/:id).
    ///
    /// 🔴 NEDEN VAR (2026-08-21): bu servis tek fonksiyonluydu — yalnız kayıt.
    /// `SessionManager.signOut()` ne yerel hatırlatıcıları iptal ediyor ne de
    /// sunucu token'ını düşürüyordu, yani ÇIKMIŞ oyuncunun cihazı push almaya
    /// devam ediyordu. Prod'da 12 cihaz kayıtlı ve push fiilen gidiyor.
    ///
    /// ⚠ Sunucu tarafı zaten kısmen koruyordu: `createOrRefreshDeviceToken`
    /// aynı cihazda YENİ giriş olduğunda sahipliği devrediyor ve eski token'ları
    /// devre dışı bırakıyor. Kapanmayan senaryo şuydu: **çıkış yapılır ve kimse
    /// girmez** — o zaman eski token `enabled: true` kalıyordu.
    func revokeDeviceToken(
        bearerToken: String,
        deviceId: String
    ) -> AnyPublisher<EmptyResponseBody, APIError> {
        let endpoint = Endpoint(path: "/notifications/devices/\(deviceId)", method: .DELETE)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
