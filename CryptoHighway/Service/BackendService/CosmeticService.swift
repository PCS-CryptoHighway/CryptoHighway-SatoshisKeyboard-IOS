//
//  CosmeticService.swift
//  CryptoHighway
//
//  [52] — İKİ GOLD SINK (Reader kararı 2026-08-23):
//    · vitrin slotu +1 → 1.000 Gold
//    · isim rengi      →   500 Gold
//
//  🔴 FİYAT VE PALET SUNUCUDAN GELİR, İSTEMCİ SABİT YAZMAZ.
//  Aksi hâlde fiyat iki yerde yaşar ve biri değişince öteki yalan söyler —
//  bu deponun kayıtlı "ekranda 7.500, Apple'da 5.000" kusurunun aynısı.
//  Bu yüzden `nextPriceGold` ve `palette` DTO'dan okunur; burada hiçbir
//  sayı ya da renk listesi HARDCODE edilmez.
//

import Foundation
import Combine

// MARK: - Models

struct CosmeticCatalog: Decodable {
    let showcase: Showcase
    let nameColor: NameColor

    struct Showcase: Decodable {
        /// Bugünkü TOPLAM slot hakkı (taban + satın alınan).
        let slots: Int
        let bonus: Int
        let maxBonus: Int
        /// `nil` → tavana ulaşıldı, satın alınacak bir şey yok.
        let nextPriceGold: Int?
    }

    struct NameColor: Decodable {
        /// Seçili palet anahtarı; `nil` → varsayılan görünüm.
        let current: String?
        /// Seçilebilir anahtarlar — SUNUCU listeler, istemci uydurmaz.
        let palette: [String]
        let priceGold: Int
    }
}

/// Sunucu her yanıtı `{ data: … }` ile sarar. Bu depoda ortak bir
/// `DataEnvelope` YOK — her servis kendi sarmalayıcısını tanımlar
/// (`AuthService`, `AppInfoService` emsali). Yeni bir genel tip eklemek
/// mevcut desenden sapma olurdu.
struct CosmeticCatalogResponse: Decodable { let data: CosmeticCatalog }
struct CosmeticPurchaseResponse: Decodable { let data: CosmeticPurchaseResult }

struct CosmeticPurchaseResult: Decodable {
    let spentGold: Int
    let showcaseSlots: Int?
    let nameColor: String?
}

private struct NameColorBody: Encodable {
    let color: String
}

// MARK: - Service

final class CosmeticService {
    static let shared = CosmeticService()
    private let client = APIClient()
    private init() {}

    /// GET /users/me/cosmetics — fiyat + mevcut durum.
    func getCatalog(bearerToken: String) -> AnyPublisher<CosmeticCatalogResponse, APIError> {
        let endpoint = Endpoint(path: "/users/me/cosmetics", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// POST /users/me/cosmetics/showcase-slot — 1 slot satın al.
    func buyShowcaseSlot(bearerToken: String) -> AnyPublisher<CosmeticPurchaseResponse, APIError> {
        let endpoint = Endpoint(path: "/users/me/cosmetics/showcase-slot", method: .POST)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// POST /users/me/cosmetics/name-color — palet anahtarı satın al.
    func buyNameColor(_ color: String, bearerToken: String) -> AnyPublisher<CosmeticPurchaseResponse, APIError> {
        let endpoint = Endpoint(path: "/users/me/cosmetics/name-color", method: .POST)
        return client.send(
            endpoint,
            body: NameColorBody(color: color),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
