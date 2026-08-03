//
//  TycoonService.swift
//  CryptoHighway
//

import Foundation
import Combine

// MARK: - Models

struct TycoonHarvestResponse: Decodable {
    let data: TycoonHarvestResult?

    // Some backends wrap in { claimed, amount, offlineHours } directly
    let claimed: Bool?
    let amount: String?
    let offlineHours: Double?

    var result: TycoonHarvestResult {
        if let data { return data }
        return TycoonHarvestResult(
            claimed: claimed ?? false,
            amount: amount ?? "0",
            offlineHours: offlineHours ?? 0
        )
    }
}

struct TycoonHarvestResult: Codable {
    let claimed: Bool
    let amount: String
    let offlineHours: Double

    var amountDouble: Double {
        Double(amount) ?? 0
    }

    /// SAYI POLİTİKASI §7b.2 FACT-6 — hasat edilip BAKİYEYE yazılan P1X.
    /// Eski `%.1fK` half-up yuvarlıyordu (1.250 → "1.3K"); oyuncu cüzdanına
    /// düşenden farklı bir sayı görüyordu. Artık tam, gruplu.
    var formattedAmount: String {
        TrueScale.exactAmount(amountDouble)
    }

    var formattedHours: String {
        String(format: "%.1f", offlineHours)
    }
}

// MARK: - Service

final class TycoonService {
    static let shared = TycoonService()
    private let client = APIClient()
    private init() {}

    /// POST /v3/tycoon/overload
    func claimPassiveHarvest(bearerToken: String) -> AnyPublisher<TycoonHarvestResponse, APIError> {
        let endpoint = Endpoint(path: "/v3/tycoon/overload", method: .POST)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
