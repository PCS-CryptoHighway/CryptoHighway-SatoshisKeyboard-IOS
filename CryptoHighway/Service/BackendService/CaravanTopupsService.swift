//
//  CaravanTopupsService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 7.11.2025.
//

import Combine
import Foundation

//MARK: Get Caravan Topups Response
struct GetCaravanTopupsResponse: Decodable {
    let data: [CaravanTopups]?
    let cursor: String?
    let limit: Int?
}

struct CaravanTopupPurchaseRequest: Encodable {
    let type: String = "TOPUP"
    let provider: String = "APPLE"
    let receipt: String
    let topupId: String
}

struct PurchaseVerificationResponse: Decodable {
    let success: Bool?
    let message: String?
    /// Sunucu yanıtı `{ data: <Purchase> }` sarmalıyla gelir
    /// (`purchase.controller.ts:19`). Eskiden bu sarmal hiç okunmuyordu.
    let data: PurchaseVerificationData?
}

/// Yanıt gövdesinden okunan iki alan: bu çağrıda GERÇEKTEN teslim edildi mi,
/// ve satırın SUNUCUDAKİ DURUMU ne.
///
/// 🔴 `status` 2026-08-29'da EKLENDİ (O-4) — VE ALAN SUNUCUDA ZATEN VARDI.
/// `purchase.controller.ts` satırın tamamını `{ data: <Purchase> }` olarak
/// döndürüyor; yani `status: "REFUNDED"` gövdede yıllardır duruyordu ve
/// istemci onu HİÇ OKUMUYORDU. Sonuç: iade edilmiş bir satın alma tekrar
/// sorulduğunda `delivered:false` geliyor, aşağıdaki eşleme onu SAHİPLİK
/// sayıyor ve oyuncuya "Already yours — nothing was charged" deniyordu.
/// O cümlenin iki yarısı da yalandı: paket hesapta DEĞİL (clawback aldı) ve
/// ücret alınıp İADE EDİLDİ.
struct PurchaseVerificationData: Decodable {
    let delivered: Bool?
    /// `PurchaseStatus` — PENDING · COMPLETED · FAILED · REFUNDED · CANCELED.
    /// Opsiyonel: eski sunucu ya da beklenmedik gövde bu alanı taşımayabilir;
    /// o hâlde davranış bugünküyle BİREBİR aynı kalır (`unreported` değil,
    /// `alreadyOwned` — çünkü `delivered` hâlâ okunabiliyor).
    let status: String?
}

/// Paket tesliminin dürüst hâlleri — abonelikteki
/// `SubscriptionGrantOutcome` kalıbının paket karşılığı.
enum PackDeliveryOutcome {
    /// Bu çağrıda gerçekten teslim edildi → tören hak edildi.
    case delivered
    /// Sunucu "zaten sende, bir şey vermedim" dedi → tören OYNAMAZ.
    case alreadyOwned
    /// 🔴 Satır GERİ ALINMIŞ (REFUNDED/CANCELED) → ne tören ne "zaten senin".
    /// Sahiplik YOK ve ücret iade edilmiş; oyuncuya söylenecek şey ayrıdır.
    case reversed
    /// Sunucu bu alanı bilmiyor (eski sürüm) → eski davranış korunur.
    case unreported
}

final class CaravanTopupsService {
    static let shared = CaravanTopupsService()
    private let client = APIClient()
    private init() {}

    func getCaravanTopups(
        limit: Int,
        cursor: String? = nil,
        query: String? = nil,
        bearerToken: String
    ) -> AnyPublisher<GetCaravanTopupsResponse, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }

        if let query, !query.isEmpty {
            queryItems.append(
                URLQueryItem(name: "query", value: "currency==\(query)")
            )
        }

        let endpoint = Endpoint(
            path: "/caravan/topups",
            method: .GET,
            queryItems: queryItems
        )

        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    // MARK: - NEW: Verify Purchase Function
    func verifyPurchase(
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
            body: body,  // Body'yi gönderiyoruz
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
