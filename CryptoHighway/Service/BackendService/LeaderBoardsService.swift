//
//  LeaderBoardsService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.11.2025.
//

import Combine
import Foundation

struct GetLeaderBoardResponse: Decodable {
    let data: [LeaderBoardData]
    let cursor: String?
    let limit: Int?
    /// F25.6 — yalnız ilk sayfada + kimlikli çağrıda gelir; yoksa/`null` ise nil.
    let me: LeaderBoardMe?
}

final class LeaderBoardsService {
    static let shared = LeaderBoardsService()
    private let client = APIClient()
    private init() {}

    //MARK: Get List LeaderBoard
    func getLeaderBoard(
        title: String,
        limit: Int,
        cursor: String?,
        queries: [String]?,
        bearerToken: String
    )
        -> AnyPublisher<GetLeaderBoardResponse, APIError>
    {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit))
        ]
        
        if let cursor, !cursor.isEmpty {
            queryItems.append(URLQueryItem(name: "cursor", value: cursor))
        }
        
        if let queries {
            for q in queries where !q.isEmpty {
                queryItems.append(URLQueryItem(name: "query", value: q))
            }
        }
        
        let endpoint = Endpoint(
            path: "/leaderboards/\(title)",
            method: .GET,
            queryItems: queryItems
        )

        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}

// MARK: - 🥇 ÖDÜL ÖNİZLEMESİ — "ne kazanacağımı bilmiyorum" (2026-08-31)

/// Bir sıralama tahtasında NE KAZANILIR — sıra aralığı + ödülün okunur özeti.
///
/// 🔴 NEDEN VAR — CANLI ŞİKÂYET (The Reader): *"ne ödül alacaklarını bile
/// bilmiyorlar."* Ölçüm haklı çıkardı: ödül tablosunu okuyan tek sunucu ucu
/// `ADMIN` kapılıydı ve iOS onu **hiç çağırmıyordu** (0 isabet). Oyuncu
/// yarıştığı şeyin karşılığını hiçbir yerde göremiyordu.
struct LeaderboardRewardTier: Decodable, Identifiable {
    let minRank: Int
    let maxRank: Int
    /// Sunucunun ürettiği okunur özet (`APS_MASTER` · `300 Gold` · …).
    /// ⚠ İstemci bunu YENİDEN BİÇİMLENDİRMEZ: iki katmanda iki biçimlendirme
    /// bir gün ayrışır ve bildirim ile ekran farklı şey söyler.
    let summary: String

    var id: String { "\(minRank)-\(maxRank)" }

    /// `1` · `2-3` · `4-10` — sıra aralığının okunur hâli.
    var rankLabel: String {
        minRank == maxRank ? "\(minRank)" : "\(minRank)-\(maxRank)"
    }
}

struct LeaderboardRewardPreview: Decodable {
    let leaderboardId: String
    let periodType: String
    /// ⚠ `false` iken ekranda ÖDÜL BÖLÜMÜ HİÇ ÇİZİLMEZ — boş bir liste
    /// göstermek "ödül var ama alamadın" gibi okunur.
    let active: Bool
    let tiers: [LeaderboardRewardTier]
}

struct LeaderboardRewardPreviewResponse: Decodable {
    let data: LeaderboardRewardPreview
}

extension LeaderBoardsService {
    /// Bu tahtada ne kazanılır — OYUNCUYA AÇIK uç.
    ///
    /// ⚠ Sunucu konfigürasyon yoksa 404 DEĞİL `active:false` + boş liste döner:
    /// *"ödül yok"* ile *"soru sorulamadı"* aynı şekle sahip olamaz. İstemci de
    /// o ayrımı korur — hata dalında `active:false` uydurulmaz, hata hatadır.
    func getRewardPreview(
        leaderboardId: String,
        periodType: String,
        bearerToken: String
    ) -> AnyPublisher<LeaderboardRewardPreviewResponse, APIError> {
        let endpoint = Endpoint(
            path: "/leaderboards/rewards/preview",
            method: .GET,
            queryItems: [
                URLQueryItem(name: "leaderboardId", value: leaderboardId),
                URLQueryItem(name: "periodType", value: periodType),
            ]
        )
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
