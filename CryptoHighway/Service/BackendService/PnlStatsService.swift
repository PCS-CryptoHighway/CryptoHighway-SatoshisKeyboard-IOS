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
        /// 🔴 `Int` DEĞİL — SUNUCU BİR ORAN ÜRETİYOR (2026-08-22).
        ///
        /// `p1xelScore.service.ts#getUnifiedPnlStats`: `goldValue = balanceValue / goldPrice`
        /// — JS kayan-nokta bölmesi, yani neredeyse HER ZAMAN kesirli
        /// (ör. `26.266033333333332`). Swift `JSONDecoder` kesirli bir JSON
        /// sayısını `Int`e sokmayı REDDEDER ve hatayı TEK ALANA değil TÜM
        /// `GetPnlAnalysisResponse` çözümlemesine yayar: `pnlAnalysis` nil
        /// kalır ve PnL Analiz ekranı BOŞ açılır.
        ///
        /// Gerçek Swift decoder ile ölçüldü:
        ///   `{"goldValue":26.266033333333332}` → ❌ dataCorrupted
        ///   `{"goldValue":26}`                 → ✅
        /// Kusur yalnız `goldPrice > 0` iken görünür; GOLD/P1X paritesinin
        /// `lastPrice`ı yokken sunucu `0` gönderir ve decode kazara başarılı
        /// olur — yani hata SESSİZ ve VERİYE BAĞLI ortaya çıkıyordu.
        ///
        /// `Double` her iki hâli de kabul eder; bu yüzden düzeltme prod
        /// verisinden BAĞIMSIZ olarak doğrudur.
        let goldValue: Double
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
