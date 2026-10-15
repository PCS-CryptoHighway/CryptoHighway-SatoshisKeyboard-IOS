//
//  PackCatalogService.swift
//  CryptoHighway
//
//  SUBMISSION BLOCKER — backend-güdümlü pack kataloğu okuma katmanı.
//  GET /purchases/packs/catalog → { data: [{ key, appleProductId, name,
//  description, gold, itemsJson, founderWindowHours }] }.
//  Sunucu yalnız aktif + vitrin-kalkanı-onaylı pack'leri döner (bugün boş
//  dizi; ASC'de ürünler aktive edilince dolar). İstemci yalnız okur —
//  görünürlük kararı tamamen server-side (StoreOffersService ile aynı kural).
//

import Combine
import Foundation

/// Tek bozuk eleman tüm kataloğu düşürmesin — eleman bazında lossy decode.
/// (Bilinmeyen alan zaten kırmaz; bu sarmalayıcı EKSİK/yanlış-tipli alanlı
/// elemanı sessizce atlar.)
private struct PackCatalogSafe<T: Decodable>: Decodable {
    let value: T?
    init(from decoder: Decoder) {
        value = try? T(from: decoder)
    }
}

struct PackCatalogItemDTO: Decodable {
    let itemCode: String
    let quantity: Int
    let level: Int?
    /// KARAR 105 (c) · Server Blok 290 add-only: katalog adı (DB `Item.name`);
    /// katalogda yoksa `null`. Eski sunucu göndermez → `nil` → kod gösterilir.
    let name: String?

    private enum CodingKeys: String, CodingKey {
        case itemCode, quantity, level, name
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        itemCode = try c.decode(String.self, forKey: .itemCode)
        // quantity/level esnek: eksikse 1x / seviyesiz kabul et — kırma.
        quantity = (try? c.decodeIfPresent(Int.self, forKey: .quantity)) ?? 1
        level = try? c.decodeIfPresent(Int.self, forKey: .level)
        name = (try? c.decodeIfPresent(String.self, forKey: .name)) ?? nil
    }
}

struct PackCatalogPackDTO: Decodable, Identifiable {
    let key: String
    let appleProductId: String
    let name: String
    let description: String?
    let gold: Int
    /// itemsJson [{itemCode, quantity, level, name}] — null/eksik/bozuk eleman toleranslı.
    let items: [PackCatalogItemDTO]
    let founderWindowHours: Int?

    var id: String { key }

    private enum CodingKeys: String, CodingKey {
        case key, appleProductId, name, description, gold
        case itemsJson, founderWindowHours
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        key = try c.decode(String.self, forKey: .key)
        appleProductId = try c.decode(String.self, forKey: .appleProductId)
        name = try c.decode(String.self, forKey: .name)
        description = try? c.decodeIfPresent(String.self, forKey: .description)
        gold = (try? c.decodeIfPresent(Int.self, forKey: .gold)) ?? 0
        let boxed = try? c.decodeIfPresent(
            [PackCatalogSafe<PackCatalogItemDTO>].self, forKey: .itemsJson)
        items = boxed?.compactMap(\.value) ?? []
        founderWindowHours = try? c.decodeIfPresent(Int.self, forKey: .founderWindowHours)
    }
}

struct PackCatalogResponse: Decodable {
    let data: [PackCatalogPackDTO]

    private enum CodingKeys: String, CodingKey { case data }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let boxed = (try? c.decode([PackCatalogSafe<PackCatalogPackDTO>].self, forKey: .data)) ?? []
        data = boxed.compactMap(\.value)
    }
}

final class PackCatalogService {
    static let shared = PackCatalogService()
    private let client = APIClient()
    private init() {}

    /// GET /purchases/packs/catalog — diğer /purchases uçlarıyla aynı
    /// authenticator arkasında (Bearer token).
    func getCatalog(bearerToken: String) -> AnyPublisher<PackCatalogResponse, APIError> {
        let endpoint = Endpoint(path: "/purchases/packs/catalog", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
