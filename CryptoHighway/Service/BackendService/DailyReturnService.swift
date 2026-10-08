//
//  DailyReturnService.swift
//  CryptoHighway
//
//  FAZ-2 — Daily Return okuma + claim katmanı.
//  Server hesaplar, iOS dumb-render eder: slot state'leri, gün sınırı,
//  claimability — hiçbir takvim mantığı istemcide yaşamaz. Flag kapalıyken
//  server available:false döner; istemcide İKİNCİ flag gate YOKTUR
//  (tek otorite server — founder deseni). P1X alanı DTO'larda yoktur.
//

import Combine
import Foundation

struct DailyReturnItemGrant: Decodable, Equatable {
    let itemCode: String
    let quantity: Int
    let level: Int
}

struct DailyReturnTrackEntry: Decodable, Equatable {
    let day: Int
    let gold: Int
    let items: [DailyReturnItemGrant]
    let milestone: Bool
    /// 'claimed' | 'next' | 'upcoming' — server hesaplar.
    let state: String
}

struct DailyReturnToday: Decodable, Equatable {
    let dateKey: String
    let cycleDay: Int
    let claimable: Bool
    let claimed: Bool
    let nextClaimAt: String?
    /// KARAR 53 (d) — bugünün ödülü bu hesapta TOPLANABİLİR mi (sunucu:
    /// `claimDaily` kapısıyla aynı Classic ödül yüklemi). `claimable` takvim
    /// gerçeği, bu kapı gerçeği. `nil` (eski sunucu) → kapı açık sayılır.
    let rewardEligible: Bool?

    /// Sunucunun KABUL EDECEĞİ toplama — reddedilecek "Topla" çizilmez.
    var toplanabilir: Bool { claimable && rewardEligible != false }
    /// Bugün alınmadı ama bu hesap toplayamaz → bağlama yolu çizilir.
    var baglamaGerekli: Bool { claimable && rewardEligible == false }
}

struct DailyReturnStreak: Decodable, Equatable {
    let current: Int
    let longest: Int
}

struct DailyReturnHomeData: Decodable, Equatable {
    let available: Bool
    let serverNow: String
    let today: DailyReturnToday?
    let streak: DailyReturnStreak?
    let track: [DailyReturnTrackEntry]?
}

struct DailyReturnHomeResponse: Decodable {
    let data: DailyReturnHomeData
}

struct DailyReturnClaimResult: Decodable, Equatable {
    let claimed: Bool
    let alreadyClaimed: Bool
    let day: Int
    let milestone: Bool
    let reward: DailyReturnReward
    let streak: DailyReturnStreak
    let nextCycleDay: Int
    let nextClaimAt: String
    let serverNow: String

    struct DailyReturnReward: Decodable, Equatable {
        let gold: Int
        let items: [DailyReturnItemGrant]
    }
}

struct DailyReturnClaimResponse: Decodable {
    let data: DailyReturnClaimResult
}

final class DailyReturnService {
    static let shared = DailyReturnService()
    private let client = APIClient()
    private init() {}

    /// GET /daily-return/home
    func getHome(bearerToken: String) -> AnyPublisher<DailyReturnHomeResponse, APIError> {
        let endpoint = Endpoint(path: "/daily-return/home", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// POST /daily-return/claim — body'siz (server istemciden tarih/tz almaz).
    func claim(bearerToken: String) -> AnyPublisher<DailyReturnClaimResponse, APIError> {
        let endpoint = Endpoint(path: "/daily-return/claim", method: .POST)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
