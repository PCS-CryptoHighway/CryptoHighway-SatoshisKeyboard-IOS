//
//  TallyService.swift
//  CryptoHighway
//
//  THE TALLY — kasanın iki ucu (2026-09-11).
//
//  GET  /tally        → vuruş toplamı · kalıcı izler · çekilmiş nişanlar
//  POST /tally/draw   → nişan çek (eşik SUNUCUDA doğrulanır, çekim idempotent)
//
//  ⚠ İstemci hiçbir vuruş ÜRETMEZ ve hiçbir eşik BİLMEZ: eşikler de yanıtta
//    gelir. Eşiği istemciye gömmek, sunucu bir sayıyı değiştirdiği gün iki
//    gerçek doğururdu.
//
import Combine
import Foundation

/// `POST /tally/draw` cevabı.
struct TallyCekimSonucu: Decodable {
    let drawn: Bool
    let replayed: Bool
    let knot: Int
    let sigilId: String
}

struct TallyDefteriResponse: Decodable {
    let data: TallyDefteri
}

struct TallyCekimResponse: Decodable {
    let data: TallyCekimSonucu
}

private struct TallyCekimIstegi: Encodable {
    let knot: Int
}

final class TallyService {
    static let shared = TallyService()
    private let client = APIClient()
    private init() {}

    func getTally(bearerToken: String) -> AnyPublisher<TallyDefteriResponse, APIError> {
        let endpoint = Endpoint(path: "/tally", method: .GET)
        return client.send(endpoint,
                           body: Optional<EmptyRequestBody>.none,
                           additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func drawSigil(knot: Int, bearerToken: String) -> AnyPublisher<TallyCekimResponse, APIError> {
        let endpoint = Endpoint(path: "/tally/draw", method: .POST)
        return client.send(endpoint,
                           body: TallyCekimIstegi(knot: knot),
                           additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
