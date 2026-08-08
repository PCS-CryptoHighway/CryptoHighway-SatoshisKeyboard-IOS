//
//  IdentityClaimService.swift
//  CryptoHighway
//
//  MİSAFİR S8 — isim töreni uçları (S4 backend sözleşmesi, §2.3):
//   GET  /users/me/identity-claim  → uygunluk (flag kapalı: yalnız enabled:false)
//   POST /users/me/identity-claim  → ilk isim (tanıkla bedava) / bedelli değişim
//
//  Hak SUNUCUDADIR (identityNamedAt) — istemci hesaplamaz, yalnız sorar.
//

import Combine
import Foundation

struct IdentityClaimStateDTO: Decodable {
    let enabled: Bool
    let eligible: Bool?
    let reason: String?
    let hasNamed: Bool?
    let renameCount: Int?
    let renameCost: RenameCost?

    struct RenameCost: Decodable {
        let currency: String
        let amount: Int
    }
}

struct IdentityClaimStateResponse: Decodable {
    let data: IdentityClaimStateDTO
}

struct IdentityClaimRequest: Encodable {
    let username: String
}

struct IdentityClaimResultDTO: Decodable {
    let username: String?
    let hasNamed: Bool?
    let renameCount: Int?
    let charged: Int?
}

struct IdentityClaimResultResponse: Decodable {
    let data: IdentityClaimResultDTO
}

final class IdentityClaimService {
    static let shared = IdentityClaimService()
    private let client = APIClient()
    private init() {}

    /// Publisher'dan İLK değeri async bekler (PurchaseService.firstValue deseni).
    private static func firstValue<P: Publisher>(_ publisher: P) async throws -> P.Output {
        for try await value in publisher.values {
            return value
        }
        throw URLError(.cannotParseResponse)
    }

    func fetchState() async throws -> IdentityClaimStateDTO {
        let token = try await Self.firstValue(FirebaseAuthService.shared.getTokenAsync())
        let endpoint = Endpoint(path: "/users/me/identity-claim", method: .GET)
        let response: IdentityClaimStateResponse = try await Self.firstValue(
            client.send(
                endpoint,
                body: Optional<IdentityClaimRequest>.none,
                additionalHeaders: ["Authorization": "Bearer \(token)"]
            )
        )
        return response.data
    }

    func claim(username: String) async throws -> IdentityClaimResultDTO {
        let token = try await Self.firstValue(FirebaseAuthService.shared.getTokenAsync())
        let endpoint = Endpoint(path: "/users/me/identity-claim", method: .POST)
        let response: IdentityClaimResultResponse = try await Self.firstValue(
            client.send(
                endpoint,
                body: IdentityClaimRequest(username: username),
                additionalHeaders: ["Authorization": "Bearer \(token)"]
            )
        )
        return response.data
    }
}
