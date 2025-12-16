//
//  AvatarService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.12.2025.
//

import Combine
import Foundation

struct GetAvatarResponse: Decodable {
    let data: [AvatarData]
}

final class AvatarService {
    static let shared = AvatarService()
    private let client = APIClient()
    private init() {}

    func getAvatar(kind: String) -> AnyPublisher<GetAvatarResponse, APIError> {
        let queryItems: [URLQueryItem] = [
            URLQueryItem(name: "kind", value: kind)
        ]
        let endpoint = Endpoint(
            path: "/avatars",
            method: .GET,
            queryItems: queryItems
        )
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none)
    }
}
