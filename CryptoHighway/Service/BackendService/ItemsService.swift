//
//  ItemsService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 29.12.2025.
//

import Combine
import Foundation

struct GetItemsByIdResponse: Decodable {
    let data: Item
}

final class ItemsService {
    static let shared = ItemsService()
    private let client = APIClient()
    private init() {}

    func getItemsById(id: String, bearerToken: String) -> AnyPublisher<
        GetItemsByIdResponse, APIError
    > {
        let endpoint = Endpoint(path: "/items/\(id)", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
