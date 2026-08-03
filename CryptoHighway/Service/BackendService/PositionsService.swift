//
//  PositionsService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 31.10.2025.
//

import Combine
import Foundation

//MARK: Positions Response
struct PositionsResponse: Decodable {
    let data: [Position]
    let limit: Int?
    let cursor: String?
    let count: Int
}

//MARK: Add Order Request
struct AddOrderRequest: Encodable {
    let takeProfitPrice: String?
    let stopLossPrice: String?
}

//MARK: Add Order Response
struct AddOrderResponse: Decodable {
    let data: AddOrderData

    struct AddOrderData: Decodable {
        let positionId: String
        let takeProfitPrice: String?
        let stopLossPrice: String?
        /// Sunucunun kabul ettiği aralık — yazma sonrası taze hâli.
        let band: TpSlBand?
        /// Seviye ŞU AN zaten geçilmişse true. Fiyat ölçülemediğinde sunucu bu
        /// alanı HİÇ göndermez (bilinmiyor ≠ false) → nil.
        let willTriggerImmediately: Bool?
    }
}

/// TP/SL gövde sözleşmesinin sürüm işareti.
///
/// Sunucu bu başlık olmadan TP/SL yazmaz ve "uygulamayı güncelle" der. Sebep:
/// eski binary sheet'i yuvarlanmış + binlik ayırıcılı metinle dolduruyor ve
/// `.current` locale ile parse ediyordu; tr_TR'de parse başarısız olunca alan
/// gövdeye hiç girmiyor ve TAM DEĞİŞTİRME semantiğiyle stop SESSİZCE
/// siliniyordu. Bu uygulama artık ham sunucu değerini `en_US_POSIX` ile
/// taşıyor — başlık tam olarak bunu beyan eder.
let TP_SL_SEMANTICS_HEADER = "X-TpSl-Semantics"
let TP_SL_SEMANTICS_VALUE = "2"

//MARK: Close Position Response
struct ClosePositionsResponse: Decodable {
    let data: Position
}

//MARK: Harvest Profit Preview Response
struct HarvestProfitsPreviewResponse: Decodable {
    let data: HarvestProfitsPreviewData
}

final class PositionsService {
    static let shared = PositionsService()
    private let client = APIClient()
    private init() {}

    //MARK: Get Positions
    func getPositions(
        bearerToken: String,
        limit: Int,
        cursor: String? = nil,
        status: String? = nil,
        mode: String? = nil
    ) -> AnyPublisher<PositionsResponse, APIError> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]

        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }

        if let status, !status.isEmpty {
            queryItems.append(
                URLQueryItem(name: "query", value: "status==\(status)")
            )
        }

        if let mode, !mode.isEmpty {
            queryItems.append(
                URLQueryItem(name: "query", value: "mode==\(mode)")
            )
        }

        let endpoint = Endpoint(
            path: "/active-intel",
            method: .GET,
            queryItems: queryItems
        )

        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )

    }
    
    //MARK: Add Order
    func addOrder(id: String, takeProfitPrice: String?, stopLossPrice: String?, bearerToken: String)->AnyPublisher<AddOrderResponse, APIError>{
        let endpoint = Endpoint(path: "/active-intel/\(id)", method: .PUT)
        let body = AddOrderRequest(takeProfitPrice: takeProfitPrice, stopLossPrice: stopLossPrice)

        return client.send(
            endpoint,
            body: body,
            additionalHeaders: [
                "Authorization": "Bearer \(bearerToken)",
                TP_SL_SEMANTICS_HEADER: TP_SL_SEMANTICS_VALUE,
            ]
        )
    }
    
    //MARK: Close Position
    func closePosition(id: String, bearerToken: String)->AnyPublisher<ClosePositionsResponse, APIError>{
        let endpoint = Endpoint(path: "/active-intel/\(id)/close", method: .POST)
        
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    //MARK: Close All-Long-Short
    func closeAllPosition(bearerToken: String, side: String? = nil)->AnyPublisher<EmptyResponseBody, APIError>{
        var queryItems: [URLQueryItem] = []
        
        if let side, !side.isEmpty {
                queryItems.append(URLQueryItem(name: "side", value: side))
            }
        
        let endpoint = Endpoint(path: "/active-intel/close-all", method: .DELETE, queryItems: queryItems)
        
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    func harvestProfitsPreview(bearerToken: String)->AnyPublisher<HarvestProfitsPreviewResponse, APIError>{
        let endpoint = Endpoint(path: "/active-intel/harvest-profits/preview", method: .GET)
        
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    //MARK: Harvest Profits
    func harvestProfits(bearerToken: String)->AnyPublisher<EmptyResponseBody, APIError>{
        let endpoint = Endpoint(path: "/active-intel/harvest-profits", method: .POST)
        
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
