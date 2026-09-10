//
//  FightArenaService.swift
//  CryptoHighway
//
//  Faz A (FightArena v2 "DŌJŌ") — okuma/koşu katmanı.
//  GET  /fight-arena/home        → { available, daily?, rewardTable?, katas? }
//  POST /fight-arena/run/start   → { runId, kata, bestTape, nextRewardPercent }
//  POST /fight-arena/run/finish  → tören payload'ı (server-authoritative skor)
//
//  Görünürlük TAMAMEN server-side (FIGHTARENA_ENABLED) — istemci yalnız
//  okur; available:false iken hub/kart hiç render edilmez (dark-launch).
//  Skorun kanonik kaynağı sunucu re-sim'idir; istemci yalnız input-tape
//  gönderir (yerel yargı yalnız anlık görsel geri bildirim içindir).
//

import Combine
import Foundation

// MARK: - DTO'lar

enum FightVerb: String, Codable, CaseIterable {
    case strike = "STRIKE"
    case parry = "PARRY"
    case art = "ART"
}

struct KataEventDTO: Decodable, Equatable {
    let atMs: Int
    let verb: FightVerb
}

struct KataDTO: Decodable, Equatable {
    let id: String
    let index: Int
    let title: String
    let line: String
    let chartVersion: Int
    let bpm: Int
    let durationMs: Int
    let events: [KataEventDTO]
}

struct TapeInputDTO: Codable, Equatable {
    let tMs: Int
    let verb: FightVerb
}

struct FightArenaHomeKataDTO: Decodable, Identifiable, Equatable {
    let id: String
    let index: Int
    let title: String
    let line: String
    let eventCount: Int
    let durationMs: Int
    let locked: Bool
    let bestScore: Int
    let bestBand: String?
    let clears: Int
    let firstClear: Bool
}

struct FightArenaDailyDTO: Decodable, Equatable {
    let fullSlotsUsed: Int
    let fullSlots: Int
    let halfSlots: Int
    let nextRewardPercent: Int
}

struct FightArenaHomeData: Decodable, Equatable {
    let available: Bool
    let serverNow: String
    let dayKey: String?
    let daily: FightArenaDailyDTO?
    let rewardTable: [String: Int]?
    let katas: [FightArenaHomeKataDTO]?
}

struct FightArenaHomeResponse: Decodable {
    let data: FightArenaHomeData
}

struct FightArenaStartData: Decodable, Identifiable, Equatable {
    let runId: String
    let serverNow: String
    let kata: KataDTO
    let bestTape: [TapeInputDTO]?
    let nextRewardPercent: Int

    var id: String { runId }
}

struct FightArenaStartResponse: Decodable {
    let data: FightArenaStartData
}

struct FightArenaFinishData: Decodable, Equatable {
    let scored: Bool
    let alreadyScored: Bool?
    let score: Int
    let scorePercent: Int
    let band: String
    let perfects: Int
    let hits: Int
    let misses: Int
    let rewardGold: Int
    let rewardSlot: Int?
    let rewardPercent: Int
    let defeated: Bool
    let firstClear: Bool
    let newBest: Bool
    let bestScore: Int
    /// MERDİVEN YASASI — bu bout kapıyı AÇTIYSA açılan düğüm; yoksa nil.
    /// Tip `FightCeremonyGate.swift`te (nöbet onu swiftc ile koşturur).
    /// Optional: eski sunucu alanı hiç göndermezse decode düşmez.
    let unlockedKata: FightUnlockedKataDTO?
}

struct FightArenaFinishResponse: Decodable {
    let data: FightArenaFinishData
}

private struct FightArenaStartBody: Encodable {
    let kataId: String
}

private struct FightArenaFinishBody: Encodable {
    let runId: String
    let tape: [TapeInputDTO]
}

// MARK: - Servis

final class FightArenaService {
    static let shared = FightArenaService()
    private let client = APIClient()
    private init() {}

    func getHome(bearerToken: String) -> AnyPublisher<FightArenaHomeResponse, APIError> {
        let endpoint = Endpoint(path: "/fight-arena/home", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func startRun(kataId: String, bearerToken: String) -> AnyPublisher<FightArenaStartResponse, APIError> {
        let endpoint = Endpoint(path: "/fight-arena/run/start", method: .POST)
        return client.send(
            endpoint,
            body: FightArenaStartBody(kataId: kataId),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func finishRun(
        runId: String,
        tape: [TapeInputDTO],
        bearerToken: String
    ) -> AnyPublisher<FightArenaFinishResponse, APIError> {
        let endpoint = Endpoint(path: "/fight-arena/run/finish", method: .POST)
        return client.send(
            endpoint,
            body: FightArenaFinishBody(runId: runId, tape: tape),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
