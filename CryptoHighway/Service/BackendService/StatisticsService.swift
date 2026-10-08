//
//  StatisticsService.swift
//  CryptoHighway
//

import Foundation
import Combine

// MARK: - Models

struct UserLeaderboardStatistics: Codable {
    let daily: PeriodBestRanks
    let weekly: PeriodBestRanks
    let monthly: PeriodBestRanks
    let allTime: AllTimeRankInfo
    /// 🆕 F25.9 — kapanan dönemlerin MÜHÜRLERİ (yalnız LFA; yeniden eskiye).
    let sealed: [SealedRankEntry]?
}

/// 🆕 F25.9 — KAPANIŞ MÜHRÜ. Sıra ve mühür anı SUNUCUDAN: `sealedAt` ödül
/// dağıtım defterinin `processedAt`ı; `nil` ⇒ dönem kapandı ama henüz
/// mühürlenmedi. İstemci tarih basamaz, hiçbir SKU tarih satamaz.
struct SealedRankEntry: Codable, Identifiable {
    let periodType: String
    let periodStart: String
    let rank: Int
    let score: String
    let sealedAt: String?

    var id: String { "\(periodType)-\(periodStart)" }
    var isSealed: Bool { sealedAt != nil }

    private static let iso: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    private static func kisaTarih(_ s: String) -> String {
        guard let d = iso.date(from: s) else { return s }
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .none
        return df.string(from: d)
    }
    var formattedPeriod: String { Self.kisaTarih(periodStart) }
    var formattedSealedAt: String? { sealedAt.map(Self.kisaTarih) }
    /// Dönem adı [Ç] — çevrilir.
    var periodLabel: String {
        switch periodType {
        case "DAILY": return AppLocale.t("stats.period.daily")
        case "WEEKLY": return AppLocale.t("stats.period.weekly")
        case "MONTHLY": return AppLocale.t("stats.period.monthly")
        default: return periodType
        }
    }
}

struct PeriodBestRanks: Codable {
    let periodType: String
    let bestRanks: [UserPastRankEntry]
}

struct UserPastRankEntry: Codable, Identifiable {
    let periodStart: String
    let rank: Int
    let score: String

    var id: String { "\(periodStart)-\(rank)" }

    var formattedScore: String {
        // SAYI POLİTİKASI §7b.5 — HALF-UP İHLALİ FIX (2026-08-20).
        // bestScore 1_999_999 iken ekran "2.0M" yazıyordu: oyuncuya YAPMADIĞI
        // işin kredisi. Kanonik geçit floor'lar → "1.9M". EFFORT sınıfı sayı
        // asla yukarı yuvarlanmaz.
        formatToShortNumber(Double(score) ?? 0, dil: AppLocale.paraDili)
    }

    var formattedPeriod: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: periodStart) else { return periodStart }
        let display = DateFormatter()
        display.dateStyle = .medium
        display.timeStyle = .none
        return display.string(from: date)
    }
}

struct AllTimeRankInfo: Codable {
    let periodType: String
    let rank: Int?
    let score: String?

    var formattedScore: String {
        guard let score else { return "-" }
        // SAYI POLİTİKASI §7b.5 — HALF-UP İHLALİ FIX (2026-08-20).
        // bestScore 1_999_999 iken ekran "2.0M" yazıyordu: oyuncuya YAPMADIĞI
        // işin kredisi. Kanonik geçit floor'lar → "1.9M". EFFORT sınıfı sayı
        // asla yukarı yuvarlanmaz.
        return formatToShortNumber(Double(score) ?? 0, dil: AppLocale.paraDili)
    }
}

/// 🔴 ZARF İKİ BİÇİMDE OKUNUR (A-17 ölçümü, 2026-10-01). Server
/// `statistics.controller.ts` `res.json(result)` yollar — `{daily, weekly,
/// monthly, allTime, sealed}`, `data` zarfı YOK. Bu tip yalnız zarfı
/// bekliyordu: her cevap `keyNotFound(data)` ile düşüyor, PROOF SKINS mühür
/// rafı "DID NOT ANSWER" diyor, LFA mühür töreni hiç ateşlenmiyordu.
/// Server'a dokunulmadı: iki biçim de aynı alana iner, tüketiciler değişmez.
struct StatisticsResponse: Decodable {
    let data: UserLeaderboardStatistics

    private enum Zarf: String, CodingKey { case data }

    init(from decoder: Decoder) throws {
        if let zarf = try? decoder.container(keyedBy: Zarf.self), zarf.contains(.data) {
            data = try zarf.decode(UserLeaderboardStatistics.self, forKey: .data)
        } else {
            data = try UserLeaderboardStatistics(from: decoder)
        }
    }
}

// MARK: - Service

final class StatisticsService {
    static let shared = StatisticsService()
    private let client = APIClient()
    private init() {}

    /// GET /statistics/{userId}/{title}
    func getStatistics(userId: String, title: String, bearerToken: String) -> AnyPublisher<StatisticsResponse, APIError> {
        let endpoint = Endpoint(path: "/statistics/\(userId)/\(title)", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
