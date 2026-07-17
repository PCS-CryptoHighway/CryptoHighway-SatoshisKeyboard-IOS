//
//  StoreOffersService.swift
//  CryptoHighway
//
//  FAZ-1 — Genesis Founder teklifi okuma katmanı.
//  GET /store-offers/founder → { available, pack?, windowEndsAt?, serverNow }.
//  Pencere ve görünürlük TAMAMEN server-side (OFFERS_ENABLED flag +
//  pack.active + createdAt+72h penceresi + daha-önce-alındı kontrolü) —
//  istemci yalnız okur, asla kendi sayaç/koşul üretmez.
//

import Combine
import Foundation

struct FounderPackItemDTO: Decodable {
    let itemCode: String
    let quantity: Int
    let level: Int?
}

struct FounderPackDTO: Decodable {
    let key: String
    let appleProductId: String
    let name: String
    let description: String?
    let gold: Int
    let items: [FounderPackItemDTO]
    /// Prisma Decimal JSON'da string gelir; StoreKit displayPrice asıl kaynak,
    /// bu yalnız fallback gösterim.
    let priceUsd: String?

    private enum CodingKeys: String, CodingKey {
        case key, appleProductId, name, description, gold, items, priceUsd
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        key = try c.decode(String.self, forKey: .key)
        appleProductId = try c.decode(String.self, forKey: .appleProductId)
        name = try c.decode(String.self, forKey: .name)
        description = try c.decodeIfPresent(String.self, forKey: .description)
        gold = try c.decode(Int.self, forKey: .gold)
        items = (try? c.decode([FounderPackItemDTO].self, forKey: .items)) ?? []
        // Decimal string YA DA number — ikisini de kabul et.
        if let s = try? c.decodeIfPresent(String.self, forKey: .priceUsd) {
            priceUsd = s
        } else if let d = try? c.decodeIfPresent(Double.self, forKey: .priceUsd) {
            priceUsd = String(format: "%.2f", d)
        } else {
            priceUsd = nil
        }
    }
}

struct FounderOfferData: Decodable {
    let available: Bool
    let serverNow: String
    let windowEndsAt: String?
    let pack: FounderPackDTO?
}

struct FounderOfferResponse: Decodable {
    let data: FounderOfferData
}

final class StoreOffersService {
    static let shared = StoreOffersService()
    private let client = APIClient()
    private init() {}

    /// GET /store-offers/founder
    func getFounderOffer(bearerToken: String) -> AnyPublisher<FounderOfferResponse, APIError> {
        let endpoint = Endpoint(path: "/store-offers/founder", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
