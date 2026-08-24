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

/// `GET /items` sayfasız (page/size verilmezse) dönen şekil — sunucunun
/// `ListResult<Item>`ı (`item.service.ts:150-157`).
struct ListItemsResponse: Decodable {
    let data: [Item]
    let totalItems: Int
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

    /// 🔴 İ3 (2026-08-24) — TÜM katalog. Bu depoda bugüne dek HİÇ çağrılmamıştı
    /// (ölçüldü: repo-wide `/items` liste ucu grep'i 0 sonuç veriyordu).
    /// `page`/`size` VERİLMEZSE sunucu sayfalamaz — 41 kalemlik katalog için
    /// tek çağrı yeter, ikinci bir "hasMore" döngüsü gerekmez.
    func getAllItems(bearerToken: String) -> AnyPublisher<
        ListItemsResponse, APIError
    > {
        let endpoint = Endpoint(path: "/items", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
