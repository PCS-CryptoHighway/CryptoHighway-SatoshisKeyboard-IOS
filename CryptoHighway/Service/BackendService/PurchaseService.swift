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

    /// POST /subscriptions/purchase (async)
    func purchaseSubscriptionAsync(
        storeProductId: String,
        transactionId: String
    ) async throws {
        let token = try await withCheckedThrowingContinuation { cont in
            _ = FirebaseAuthService.shared.getTokenAsync()
                .sink(
                    receiveCompletion: { completion in
                        if case .failure(let error) = completion {
                            cont.resume(throwing: error)
                        }
                    },
                    receiveValue: { token in
                        cont.resume(returning: token)
                    }
                )
        }

        let _: SubscriptionPurchaseResponse = try await withCheckedThrowingContinuation { cont in
            _ = purchaseSubscription(
                storeProductId: storeProductId,
                transactionId: transactionId,
                bearerToken: token
            )
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        cont.resume(throwing: error)
                    }
                },
                receiveValue: { response in
                    cont.resume(returning: response)
                }
            )
        }
    }

    /// POST /purchases type: ITEM (async)
    func purchaseItemAsync(
        caravanItemId: String,
        transactionId: String
    ) async throws {
        let token = try await withCheckedThrowingContinuation { cont in
            _ = FirebaseAuthService.shared.getTokenAsync()
                .sink(
                    receiveCompletion: { completion in
                        if case .failure(let error) = completion {
                            cont.resume(throwing: error)
                        }
                    },
                    receiveValue: { token in
                        cont.resume(returning: token)
                    }
                )
        }

        let _: PurchaseVerificationResponse = try await withCheckedThrowingContinuation { cont in
            _ = purchaseItem(
                caravanItemId: caravanItemId,
                transactionId: transactionId,
                bearerToken: token
            )
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        cont.resume(throwing: error)
                    }
                },
                receiveValue: { response in
                    cont.resume(returning: response)
                }
            )
        }
    }

    /// POST /purchases type: PACK (async) — backend appleProductId ile
    /// PackDefinition'ı bulur, EconomyService fasadından idempotent grant eder.
    func purchasePackAsync(
        packProductId: String,
        transactionId: String
    ) async throws {
        let token = try await withCheckedThrowingContinuation { cont in
            _ = FirebaseAuthService.shared.getTokenAsync()
                .sink(
                    receiveCompletion: { completion in
                        if case .failure(let error) = completion {
                            cont.resume(throwing: error)
                        }
                    },
                    receiveValue: { token in
                        cont.resume(returning: token)
                    }
                )
        }

        let _: PurchaseVerificationResponse = try await withCheckedThrowingContinuation { cont in
            _ = purchasePack(
                packProductId: packProductId,
                transactionId: transactionId,
                bearerToken: token
            )
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        cont.resume(throwing: error)
                    }
                },
                receiveValue: { response in
                    cont.resume(returning: response)
                }
            )
        }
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
}
