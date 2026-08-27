//
//  BarterService.swift
//  CryptoHighway
//
//  TAKAS (BARTER) — item ↔ item, para YOK (M3, 2026-08-27).
//

// ─────────────────────────────────────────────────────────────────────────────
// ⚠ AD `Trade` DEĞİL. Sözlükte `Trade` = item↔Gold satışı, `P2PTrade` = para
// birimi değişimi. Bu üçüncü kavram ikisinden de ayrı ([[glossary_naming]]).
//
// 🔴 SUNUCUNUN EN ÖNEMLİ KURALI BURADA DEĞİL, AMA BİLİNMELİ:
// masaya HER dokunuş İKİ KİLİDİ BİRDEN düşürür. Sebebi son-saniye
// dolandırıcılığı: A değerli kalem gösterir, B onaylar, A teklifi değersizle
// DEĞİŞTİRİR. İstemci bu kuralı uygulamaz — sunucudan gelen kilit durumunu
// GÖSTERİR. Kuralı iki yerde yazmak, bir gün ayrışan iki gerçek demektir.
// ─────────────────────────────────────────────────────────────────────────────

import Combine
import Foundation

struct BarterKalemGovde: Codable {
    let userItemId: String
    let quantity: Int
}

struct CreateBarterBody: Encodable {
    let toUserId: String
}

struct CreateBarterResponse: Decodable {
    let data: Created
    struct Created: Decodable {
        let id: String
        let expiresAt: String
    }
}

struct SetBarterItemsBody: Encodable {
    let items: [BarterKalemGovde]
}

struct SetBarterItemsResponse: Decodable {
    let data: Sonuc
    struct Sonuc: Decodable {
        let barterId: String
        let count: Int
    }
}

struct LockBarterResponse: Decodable {
    let data: Sonuc
    struct Sonuc: Decodable {
        let status: String
        let executed: Bool
    }
}

struct CancelBarterResponse: Decodable {
    let data: Sonuc
    struct Sonuc: Decodable { let status: String }
}

/// Açık teklif — sunucunun `listBarters` satırı.
struct BarterOzet: Decodable, Identifiable {
    let id: String
    let status: String
    let fromUserId: String
    let toUserId: String
    let fromLocked: Bool
    let toLocked: Bool
    let expiresAt: String
    let items: [BarterItemOzet]
}

struct BarterItemOzet: Decodable, Identifiable {
    let id: String
    let ownerId: String
    let userItemId: String
    let itemId: String
    let quantity: Int
}

struct ListBartersResponse: Decodable {
    let data: [BarterOzet]
}

final class BarterService {
    static let shared = BarterService()
    private let client = APIClient()
    private init() {}

    func create(toUserId: String, bearerToken: String)
        -> AnyPublisher<CreateBarterResponse, APIError>
    {
        client.send(
            Endpoint(path: "/barters", method: .POST),
            body: CreateBarterBody(toUserId: toUserId),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func list(bearerToken: String) -> AnyPublisher<ListBartersResponse, APIError> {
        client.send(
            Endpoint(path: "/barters", method: .GET),
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// Kendi masanı AYARLA — tam liste (ekleme değil, DEĞİŞTİRME).
    ///
    /// ⚠ Sunucu bu çağrıda İKİ KİLİDİ BİRDEN düşürür. İstemci bunu bilmek
    /// zorunda değil ama GÖSTERMEK zorunda: masayı değiştiren taraf, karşı
    /// tarafın onayını da geçersiz kılar.
    func setItems(barterId: String, items: [BarterKalemGovde], bearerToken: String)
        -> AnyPublisher<SetBarterItemsResponse, APIError>
    {
        client.send(
            Endpoint(path: "/barters/\(barterId)/items", method: .PUT),
            body: SetBarterItemsBody(items: items),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func lock(barterId: String, bearerToken: String)
        -> AnyPublisher<LockBarterResponse, APIError>
    {
        client.send(
            Endpoint(path: "/barters/\(barterId)/lock", method: .POST),
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func cancel(barterId: String, bearerToken: String)
        -> AnyPublisher<CancelBarterResponse, APIError>
    {
        client.send(
            Endpoint(path: "/barters/\(barterId)", method: .DELETE),
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
