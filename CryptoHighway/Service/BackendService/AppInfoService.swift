//
//  AppInfoService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.12.2025.
//

import Foundation
import Combine

struct AppInfo: Decodable {
    let id: String
    let platform: String
    let minVersion: String
    let currentVersion: String
}
//MARK: Get App Info Response

struct GetAppInfoResponse: Decodable {
    let data: AppInfo
}

final class AppInfoService {
    static let shared = AppInfoService()
    private let client = APIClient()
    private init () {}
    
    func getAppInfo() -> AnyPublisher<GetAppInfoResponse, APIError> {
        let endpoint = Endpoint(path: "/app-info/IOS", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none)
    }
}
