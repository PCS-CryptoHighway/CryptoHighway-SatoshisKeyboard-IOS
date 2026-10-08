//
//  QuestService.swift
//  CryptoHighway
//
//  Dalga 12 (FAZ-2 quest-engine v1) — günlük görev okuma/claim katmanı.
//  GET /quests/home → { available, dayKey?, quests? }
//  POST /quests/claim { code } → { claimed, reward? }
//  Görünürlük TAMAMEN server-side (QUESTS_ENABLED + tanım active) —
//  istemci yalnız okur; available:false iken hiçbir şey render edilmez.
//

import Combine
import Foundation

struct QuestRewardItemDTO: Decodable, Equatable {
    let itemCode: String
    let quantity: Int
    let level: Int?
}

struct QuestEntryDTO: Decodable, Identifiable, Equatable {
    let code: String
    let title: String
    let line: String?
    let metric: String
    let target: Int
    let progress: Int
    let completed: Bool
    let claimed: Bool
    let rewardGold: Int
    let rewardItems: [QuestRewardItemDTO]

    var id: String { code }
}

struct QuestHomeData: Decodable, Equatable {
    let available: Bool
    let serverNow: String
    let dayKey: String?
    let quests: [QuestEntryDTO]?
    /// KARAR 53 (d) — günün görevleri bu hesapta TOPLANABİLİR mi (sunucu:
    /// `claimQuest` kapısıyla aynı Classic ödül yüklemi). `false` → "Topla"
    /// yerine bağlama yolu; ilerleme yine akar. `nil` (eski sunucu) → açık.
    let rewardEligible: Bool?

    /// Bu hesap kapıdan geçemiyor (yalnız açık `false`).
    var baglamaGerekli: Bool { rewardEligible == false }
}

struct QuestHomeResponse: Decodable {
    let data: QuestHomeData
}

struct QuestClaimBody: Encodable {
    let code: String
}

struct QuestClaimData: Decodable {
    let claimed: Bool
    let alreadyClaimed: Bool?
    struct Reward: Decodable {
        let gold: Int
        let items: [QuestRewardItemDTO]
    }
    let reward: Reward?
}

struct QuestClaimResponse: Decodable {
    let data: QuestClaimData
}

final class QuestService {
    static let shared = QuestService()
    private let client = APIClient()
    private init() {}

    func getHome(bearerToken: String) -> AnyPublisher<QuestHomeResponse, APIError> {
        let endpoint = Endpoint(path: "/quests/home", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func claim(code: String, bearerToken: String) -> AnyPublisher<QuestClaimResponse, APIError> {
        let endpoint = Endpoint(path: "/quests/claim", method: .POST)
        return client.send(
            endpoint,
            body: QuestClaimBody(code: code),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
