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
}

struct SubscriptionPurchaseResponse: Decodable {
    let data: SubscriptionData?

    struct SubscriptionData: Decodable {
        let id: String?
        let status: String?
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
    func purchaseSubscriptionAsync(
        storeProductId: String,
        transactionId: String
    ) async throws {
        let token = try await Self.firstValue(FirebaseAuthService.shared.getTokenAsync())
        let _: SubscriptionPurchaseResponse = try await Self.firstValue(
            purchaseSubscription(
                storeProductId: storeProductId,
                transactionId: transactionId,
                bearerToken: token
            )
        )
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
    func purchasePackAsync(
        packProductId: String,
        transactionId: String
    ) async throws {
        let token = try await Self.firstValue(FirebaseAuthService.shared.getTokenAsync())
        let _: PurchaseVerificationResponse = try await Self.firstValue(
            purchasePack(
                packProductId: packProductId,
                transactionId: transactionId,
                bearerToken: token
            )
        )
    }

    // MARK: - Combine publishers

    /// POST /subscriptions/purchase
    func purchaseSubscription(
        storeProductId: String,
        transactionId: String,
        bearerToken: String
    ) -> AnyPublisher<SubscriptionPurchaseResponse, APIError> {
        let body = SubscriptionPurchaseRequest(
            provider: "APPLE",
            receipt: transactionId,
            storeProductId: storeProductId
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
