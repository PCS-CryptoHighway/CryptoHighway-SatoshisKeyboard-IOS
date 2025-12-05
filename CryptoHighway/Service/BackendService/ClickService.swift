//
//  ClickService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.12.2025.
//

import Foundation
import Combine

struct ClickResponse: Decodable {
    let message: String
}

final class ClickService {
    static let shared = ClickService()
    private let client = APIClient()
    private init () {}
    
    func click(bearerToken: String) -> AnyPublisher<ClickResponse, APIError> {
        let endpoint = Endpoint(path: "/click", method: .POST)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
