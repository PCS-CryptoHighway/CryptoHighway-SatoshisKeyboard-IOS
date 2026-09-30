//
//  PurchaseService.swift
//  CryptoHighway
//
//  Backend purchase calls for subscriptions and item packs.
//

import Combine
import Foundation

// MARK: - Subscription Purchase

struct SubscriptionPurchaseRequest: Encodable {
    let provider: String
    let receipt: String
    let storeProductId: String
    /// 21.302 — Apple imzalı işlem belgesi (yalnız bilinçli eylemlerde; nil ise alan gönderilmez).
    var signedTransaction: String? = nil
}

struct SubscriptionPurchaseResponse: Decodable {
    let data: SubscriptionData?

    struct SubscriptionData: Decodable {
        let id: String?
        let status: String?
        /// FİİLEN VERİLENİN ÖZETİ — teslim töreninin tek doğru kaynağı.
        let grant: GrantSummaryDTO?
        /// Sunucu bu alanı BİLDİRDİ mi. `grant == nil` iki AYRI şey olabilir:
        /// anahtar hiç yok (eski sunucu sürümü) ya da `null` (replay — hiçbir
        /// şey verilmedi). İkisi ayırt edilmezse ya sahte tören oynar ya da
        /// gerçek teslim sessiz geçer. `contains` tek dürüst ayraçtır.
        let grantReported: Bool

        private enum CodingKeys: String, CodingKey { case id, status, grant }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            id = try c.decodeIfPresent(String.self, forKey: .id)
            status = try c.decodeIfPresent(String.self, forKey: .status)
            grant = try c.decodeIfPresent(GrantSummaryDTO.self, forKey: .grant)
            grantReported = c.contains(.grant)
        }
    }
}

/// Satın alma sonrası teslim töreninin üç dürüst hâli.
enum SubscriptionGrantOutcome {
    /// Sunucu ne verdiğini söyledi → tören GERÇEK içerikle oynar.
    case granted(GrantSummaryDTO)
    /// Sunucu "hiçbir şey vermedim" dedi (replay) → tören OYNAMAZ.
    case nothingGranted
    /// Sunucu bu alanı bilmiyor (eski sürüm) → temsilî şeride düşülür.
    case unreported
}

/// Sunucunun `grantTierRewards`'tan dönen özeti (`subscription-grant.service.ts`).
/// NEDEN VAR (2026-08-12): istemci grant'ı TEMSİLÎ kuruyordu — her item
/// `.standard`, adet 1. Sunucu ise Tier 3'te teçhizatı **seviye 10**, Tier 4'te
/// ayrıca 4 master + 20 boost parşömeni veriyor. Eksik-iddia da yanlış beyandır.
struct GrantSummaryDTO: Decodable {
    let p1x: String?
    let gold: Int
    let items: [Line]

    struct Line: Decodable {
        let itemCode: String
        let quantity: Int
        let level: Int
    }
}

// MARK: - Item Purchase (Starter Pack, etc.)

struct ItemPurchaseRequest: Encodable {
    let type: String = "ITEM"
    let provider: String = "APPLE"
    let receipt: String
    let caravanItemId: String
}

struct ItemPurchaseResponse: Decodable {
    let id: String?
    let status: String?
}

// MARK: - Pack Purchase (FAZ-1 — Genesis Founder vb. çok-içerikli paketler)

struct PackPurchaseRequest: Encodable {
    let type: String = "PACK"
    let provider: String = "APPLE"
    let receipt: String
    let packProductId: String
}

// MARK: - Service

final class PurchaseService {
    static let shared = PurchaseService()
    private let client = APIClient()
    private init() {}

    // MARK: - Async wrappers (for use in SwiftUI Task blocks)
    //
    // 2026-07-18 KRİTİK FIX (denetim bulgusu #1/#10): eski desen
    // `withCheckedThrowingContinuation { _ = publisher.sink(...) }` idi —
    // AnyCancellable statement sonunda deinit olup aboneliği İPTAL ediyordu;
    // Firebase token callback'i ve network cevabı asla teslim edilmiyor,
    // continuation sonsuza dek askıda kalıyordu. Sonuç: kullanıcı Apple'a
    // ÖDÜYOR ama backend grant çağrısı hiç atılmıyordu (founder/abonelik/
    // item üç yol da). Yeni desen: Combine `.values` (AsyncThrowingPublisher)
    // — abonelik async iterasyon boyunca yaşar, iptal/deinit sınıfı sorun
    // yapısal olarak imkânsız.

    /// Publisher'dan İLK değeri async bekler; değer gelmeden biterse fırlatır.
    private static func firstValue<P: Publisher>(_ publisher: P) async throws -> P.Output {
        for try await value in publisher.values {
            return value
        }
        throw URLError(.cannotParseResponse)
    }

    /// POST /subscriptions/purchase (async)
    /// Dönüş: sunucunun FİİLEN uyguladığı grant özeti — teslim töreni bundan
    /// kurulur. `nil` = grant uygulanmadı (replay), tören gösterilmez.
    @discardableResult
    func purchaseSubscriptionAsync(
        storeProductId: String,
        transactionId: String
    ) async throws -> SubscriptionGrantOutcome {
        let token = try await Self.firstValue(FirebaseAuthService.shared.getTokenAsync())
        // 21.302 — işlem bilinçli bir eylemden geldiyse (satın al · geri yükle)
        // Apple'ın imzalı belgesi de gider; arka plan yolunda nil kalır.
        let belge = await IAPManager.shared.sahiplikBelgesi(UInt64(transactionId) ?? 0)
        let response: SubscriptionPurchaseResponse = try await Self.firstValue(
            purchaseSubscription(
                storeProductId: storeProductId,
                transactionId: transactionId,
                bearerToken: token,
                signedTransaction: belge
            )
        )
        guard let data = response.data, data.grantReported else { return .unreported }
        guard let grant = data.grant else { return .nothingGranted }
        return .granted(grant)
    }

    /// POST /purchases type: ITEM (async)
    func purchaseItemAsync(
        caravanItemId: String,
        transactionId: String
    ) async throws {
        let token = try await Self.firstValue(FirebaseAuthService.shared.getTokenAsync())
        let _: PurchaseVerificationResponse = try await Self.firstValue(
            purchaseItem(
                caravanItemId: caravanItemId,
                transactionId: transactionId,
                bearerToken: token
            )
        )
    }

    /// POST /purchases type: TOPUP (async) — recovery/pending yolu için.
    /// Direct topup CaravanTopupsService kullanır; notifyBackend buradan AYNI
    /// /purchases type:TOPUP + topupId(UUID) isteğini gönderir (recovery = direct).
    func purchaseTopupAsync(
        topupId: String,
        transactionId: String
    ) async throws {
        let token = try await Self.firstValue(FirebaseAuthService.shared.getTokenAsync())
        let _: PurchaseVerificationResponse = try await Self.firstValue(
            purchaseTopup(
                topupId: topupId,
                transactionId: transactionId,
                bearerToken: token
            )
        )
    }

    /// POST /purchases type: PACK (async) — backend appleProductId ile
    /// PackDefinition'ı bulur, EconomyService fasadından idempotent grant eder.
    ///
    /// DÖNÜŞ (2026-08-12): sunucunun bu çağrıda GERÇEKTEN teslim edip
    /// etmediği. Eskiden gövde `let _: ...` ile atılıyordu; sonuç olarak
    /// non-consumable bir paket ikinci kez satın alındığında sunucu hiçbir şey
    /// vermediği hâlde istemci koşulsuz "PACK SECURED" töreni oynatıp içerik
    /// listesini yeniden basıyordu (`purchase.service.ts:330-349` idempotent
    /// dalı). Abonelik yolu bu ayrımı zaten yapıyor —
    /// `SubscriptionGrantOutcome.nothingGranted`.
    ///
    /// `.unreported`: eski sunucu bu alanı bilmiyor → çağıran ESKİ davranışa
    /// düşer (tören oynar). Sessiz sessizlik değil, bilinçli geriye-uyumluluk.
    @discardableResult
    func purchasePackAsync(
        packProductId: String,
        transactionId: String
    ) async throws -> PackDeliveryOutcome {
        let token = try await Self.firstValue(FirebaseAuthService.shared.getTokenAsync())
        let res: PurchaseVerificationResponse = try await Self.firstValue(
            purchasePack(
                packProductId: packProductId,
                transactionId: transactionId,
                bearerToken: token
            )
        )
        guard let delivered = res.data?.delivered else { return .unreported }
        if delivered { return .delivered }
        // 🔴 O-4: `delivered == false` TEK BAŞINA "sahiplik" DEMEK DEĞİL.
        // Geri alınmış (REFUNDED/CANCELED) bir satır da bu daldan geçer ve
        // eskiden "zaten senin" diye raporlanıyordu — sahiplik yokken.
        // Durum bilinmiyorsa bugünkü davranış AYNEN korunur.
        switch res.data?.status?.buyukHarf(.kod) {
        case "REFUNDED", "CANCELED": return .reversed
        default: return .alreadyOwned
        }
    }

    // MARK: - Combine publishers

    /// POST /subscriptions/purchase
    func purchaseSubscription(
        storeProductId: String,
        transactionId: String,
        bearerToken: String,
        signedTransaction: String? = nil
    ) -> AnyPublisher<SubscriptionPurchaseResponse, APIError> {
        let body = SubscriptionPurchaseRequest(
            provider: "APPLE",
            receipt: transactionId,
            storeProductId: storeProductId,
            signedTransaction: signedTransaction
        )

        let endpoint = Endpoint(
            path: "/subscriptions/purchase",
            method: .POST
        )

        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// POST /purchases (type: PACK)
    func purchasePack(
        packProductId: String,
        transactionId: String,
        bearerToken: String
    ) -> AnyPublisher<PurchaseVerificationResponse, APIError> {
        let body = PackPurchaseRequest(
            receipt: transactionId,
            packProductId: packProductId
        )

        let endpoint = Endpoint(
            path: "/purchases",
            method: .POST
        )

        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// POST /purchases (type: ITEM)
    func purchaseItem(
        caravanItemId: String,
        transactionId: String,
        bearerToken: String
    ) -> AnyPublisher<PurchaseVerificationResponse, APIError> {
        let body = ItemPurchaseRequest(
            receipt: transactionId,
            caravanItemId: caravanItemId
        )

        let endpoint = Endpoint(
            path: "/purchases",
            method: .POST
        )

        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// POST /purchases (type: TOPUP) — CaravanTopupsService ile aynı kontrat
    /// (CaravanTopupPurchaseRequest: type TOPUP, provider APPLE, receipt, topupId).
    func purchaseTopup(
        topupId: String,
        transactionId: String,
        bearerToken: String
    ) -> AnyPublisher<PurchaseVerificationResponse, APIError> {
        let body = CaravanTopupPurchaseRequest(
            receipt: transactionId,
            topupId: topupId
        )

        let endpoint = Endpoint(
            path: "/purchases",
            method: .POST
        )

        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
