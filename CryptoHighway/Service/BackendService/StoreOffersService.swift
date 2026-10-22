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
    /// KARAR 105 (c) · Server Blok 290 add-only: katalog adı; yoksa `nil` → kod.
    let name: String?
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

// MARK: - Dalga 10 (FAZ-1 offer-engine v1) — server-driven teklif rayı

struct RailOfferPayloadDTO: Decodable {
    let purchaseTab: String?
    let appleProductId: String?
    let packKey: String?
    /// Anchor-pricing (FAZ-1 tam sürüm, Omnibus-uyumlu) — paketin à-la-carte
    /// içerik değeri (Gold). anchorLabel dürüst çerçeve metni; ikisi de
    /// server'dan gelir, istemci sahte değer üretmez.
    let anchorGold: Int?
    let anchorLabel: String?
}

struct RailOfferDTO: Decodable, Identifiable, Equatable {
    let code: String
    let kind: String
    let title: String
    let line: String?
    let priority: Int
    let endsAt: String?
    let payload: RailOfferPayloadDTO?

    var id: String { code }

    static func == (lhs: RailOfferDTO, rhs: RailOfferDTO) -> Bool {
        lhs.code == rhs.code && lhs.endsAt == rhs.endsAt && lhs.priority == rhs.priority
    }
}

struct OfferRailData: Decodable {
    let serverNow: String
    let offers: [RailOfferDTO]
}

struct OfferRailResponse: Decodable {
    let data: OfferRailData
}

struct OfferEventBody: Encodable {
    let templateCode: String
    let type: String
}

struct OfferEventResponse: Decodable {
    struct OK: Decodable { let ok: Bool }
    let data: OK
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

    /// GET /store-offers/rail — sunucu-taraflı kişiselleştirilmiş ray.
    func getOfferRail(bearerToken: String) -> AnyPublisher<OfferRailResponse, APIError> {
        let endpoint = Endpoint(path: "/store-offers/rail", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// POST /store-offers/event — huni telemetrisi (view/tap/purchase).
    func postOfferEvent(
        templateCode: String,
        type: String,
        bearerToken: String
    ) -> AnyPublisher<OfferEventResponse, APIError> {
        let endpoint = Endpoint(path: "/store-offers/event", method: .POST)
        return client.send(
            endpoint,
            body: OfferEventBody(templateCode: templateCode, type: type),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
