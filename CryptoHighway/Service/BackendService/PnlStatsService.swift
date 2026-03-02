//
//  PnlStatsService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.02.2026.
//

import Combine
import Foundation

struct GetPnlStatsResponse: Decodable {
    let data: PnlStatsData

    struct PnlStatsData: Decodable {
        let currentNetWorth: Double
        let pnl24h: PnlSubData
        let pnl7d: PnlSubData

        struct PnlSubData: Decodable {
            let value: Double
            let percentage: Double
        }
    }
}

struct GetPnlAnalysisResponse: Decodable {
    let data: PnlAnalysisData

    struct PnlAnalysisData: Decodable {
        let balance: PnlAnalysisBalance
        let totalPnl: PnlAnalysisSubData
        let unrealizedPnl: PnlAnalysisSubData
        let realizedPnl: PnlAnalysisSubData
    }

    struct PnlAnalysisBalance: Decodable {
        let value: Int
        let goldValue: Int
    }

    struct PnlAnalysisSubData: Decodable {
        let value: Double
        let percentage: Double
        let trend: String
    }
}

final class PnlStatsService {
    static let shared = PnlStatsService()
    private let client = APIClient()
    private init() {}

    func getPnlStats(bearerToken: String) -> AnyPublisher<
        GetPnlStatsResponse, APIError
    > {
        let endpoint = Endpoint(path: "/pnl/stats", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func getPnlAnalysis(bearerToken: String) -> AnyPublisher<
        GetPnlAnalysisResponse, APIError
    > {
        let endpoint = Endpoint(path: "/pnl/analysis", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
