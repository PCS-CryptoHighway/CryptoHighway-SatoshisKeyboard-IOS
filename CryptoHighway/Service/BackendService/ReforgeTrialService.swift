//
//  ReforgeTrialService.swift
//  CryptoHighway
//
//  REFORGE TRIAL — okuma + başlatma katmanı (MLBB trial DNA'sı).
//  Server hesaplar, iOS dumb-render: eligibility, kullanım sayacı, pencere,
//  sahiplik-yolu (pathOpen) — hiçbir trial mantığı istemcide yaşamaz.
//  Flag kapalıyken server available:false döner; istemcide İKİNCİ flag
//  gate YOKTUR (tek otorite server — DailyReturn deseni).
//

import Combine
import Foundation

struct ReforgeTrialStatusData: Decodable, Equatable {
    let available: Bool
    let serverNow: String
    /// Başlatabilir: flag açık + henüz başlamamış + klavyesi tadın altında.
    let eligible: Bool
    let started: Bool
    let active: Bool
    let completed: Bool
    /// SAHİPLİK YOLU açık: tamamladı ve tadı henüz kazanmadı (sessiz köprü).
    let pathOpen: Bool
    let tierLevel: Int?
    /// tierLevel + 1 — server türetir; istemci leverage HESAPLAMAZ.
    let leverage: Int?
    let tierLabel: String?
    let usesTotal: Int?
    let usesRemaining: Int?
    let endsAt: String?
}

struct ReforgeTrialStatusResponse: Decodable {
    let data: ReforgeTrialStatusData
}

final class ReforgeTrialService {
    static let shared = ReforgeTrialService()
    private let client = APIClient()
    private init() {}

    /// GET /trial/reforge/status
    func getStatus(bearerToken: String) -> AnyPublisher<ReforgeTrialStatusResponse, APIError> {
        let endpoint = Endpoint(path: "/trial/reforge/status", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// POST /trial/reforge/start — body'siz, idempotent (server unique grant).
    func start(bearerToken: String) -> AnyPublisher<ReforgeTrialStatusResponse, APIError> {
        let endpoint = Endpoint(path: "/trial/reforge/start", method: .POST)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
