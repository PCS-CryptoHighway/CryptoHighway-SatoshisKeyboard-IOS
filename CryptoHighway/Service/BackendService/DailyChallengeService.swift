//
//  DailyChallengeService.swift
//  CryptoHighway
//
//  Plan §16.3 — Daily LFA Challenge backend integration.
//  GET /daily-challenge/today returns deterministic UTC-day modifier.
//

import Foundation
import Combine

struct DailyChallengeModifier: Decodable, Equatable {
    let id: String
    let title: String
    let description: String
    let bonusMultiplier: Double
    let targetScore: Int
    /// Server 2026-10-08 (`sk-tr-info-rol` 54f07c00): her değiştirici `tr`
    /// taşır — ad kanonik oyun adı (iki dilde aynı), gövde Türkçe. Eski
    /// sunucu göndermez → `nil`.
    let tr: Ceviri?

    struct Ceviri: Decodable, Equatable {
        let title: String
        let description: String
    }

    /// Ekrana basılan ad — tek kapı (`sunucu_tr_alani_guard` D2/D3).
    var gosterilenAd: String {
        AppLocale.code == "tr" ? (tr?.title ?? title) : title
    }

    /// Ekrana basılan gövde. TR'de `tr` yoksa İngilizce gövdeye DÜŞMEZ: "—".
    var gosterilenAciklama: String {
        AppLocale.code == "tr" ? (tr?.description ?? "—") : description
    }
}

/// İÇ-A6 (2026-09-04) — haftalık rayın bir hücresi. Sunucu `getTodayChallenge`
/// bugünden sonraki günleri `upcoming` ile verir (`getModifierForDate`,
/// deterministik `% 7`). Ray yalnız GÖSTERİMDİR: hedef/kese burada basılmaz,
/// LFA mekaniğine dokunmaz. Eski sunucu bu alanı göndermez → `nil` → kart yok.
struct UpcomingDayDTO: Decodable, Equatable {
    /// ISO gün, `YYYY-MM-DD` (UTC gece yarısı).
    let date: String
    let modifier: DailyChallengeModifier
}

struct DailyChallengeData: Decodable, Equatable {
    let date: String
    let modifier: DailyChallengeModifier
    let resetsAt: String
    let serverTime: String
    /// 2026-05-05 — Daily server-issued market position offer. Backend her gün
    /// servis ediyor. iOS "Take Today's Position" CTA'sını bu alana göre
    /// gösterir; nil ise fallback "Play Today's Challenge" CTA'sı.
    let marketOffer: MarketOffer?
    /// İÇ-A6 — bugünden sonraki günler (sunucu 6 verir). ADDITIVE alan:
    /// eski sunucu göndermez, nil kalır; `DailyChallengeView` o zaman haftalık
    /// rayı hiç çizmez. Nöbet: tools/numbers/haftalik_ray_guard.py
    let upcoming: [UpcomingDayDTO]?

    private enum CodingKeys: String, CodingKey {
        case date, modifier, resetsAt, serverTime, marketOffer, upcoming
    }

    /// DAYANIKLI DECODE. `marketOffer.side` sunucu/admin
    /// tarafından yazılan serbest bir string; sözlük değişirse (ya da admin
    /// beklenmedik bir kelime girerse) katı enum decode'u THROW edip TÜM daily
    /// challenge yanıtını çöpe atıyordu (ekran boş kalırdı). Artık yalnız
    /// teklif düşer: `marketOffer = nil` → fallback "Play Today's Challenge".
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        date = try c.decode(String.self, forKey: .date)
        modifier = try c.decode(DailyChallengeModifier.self, forKey: .modifier)
        resetsAt = try c.decode(String.self, forKey: .resetsAt)
        serverTime = try c.decode(String.self, forKey: .serverTime)
        marketOffer = try? c.decodeIfPresent(MarketOffer.self, forKey: .marketOffer)
        // Aynı dayanıklılık: ray bozuk/eksik gelirse yalnız ray düşer, bugünün
        // görevi ekranda kalır (katı decode TÜM yanıtı çöpe atardı).
        upcoming = try? c.decodeIfPresent([UpcomingDayDTO].self, forKey: .upcoming)
    }
}

/// Daily market position offer. Admin panel DB'den okuyor.
///
/// Backend bu uçta `side` alanını HAM bırakıyor ("ATTACK"/"REINFORCE") —
/// bilerek: sahadaki eski sürüm o alanı katı bir enum ile decode ediyor,
/// başka bir kelime TÜM daily-challenge yanıtını düşürürdü. Doğru yön
/// additive `direction` alanıyla iniyor. Burada ikisi de tolere edilir.
struct MarketOffer: Decodable, Equatable {
    let coin: String       // "BTC" | "ETH" | "SOL"
    /// Donmuş/ham kelime — doğrudan gösterilmez.
    let side: String
    /// ADDITIVE doğru yön ("LONG"/"SHORT"); eski backend göndermez.
    let direction: String?
    let sizeP1x: Double
    let leverage: Int
    let note: String?

    /// Teklifin çözülmüş yönü — tek karar noktası (SideFormatter.swift).
    var resolved: TradeDirection { resolveDirection(direction: direction, side: side) }
    /// UI kelimesi — ham DB kelimesi ("ATTACK") hiçbir yüzeye sızmaz.
    var displayName: String { resolved.displayName }
    var isShort: Bool { resolved.isShort }
}

private struct DailyChallengeWrapper: Decodable {
    let data: DailyChallengeData
}

// MARK: - Phase 2 — Status + Claim

struct DailyChallengeStatus: Decodable, Equatable {
    let date: String
    let modifier: DailyChallengeModifier
    let currentChain: Int
    let targetChain: Int
    let hasMet: Bool
    let claimed: Bool
    let rewardP1x: Int
    /// KARAR 53 (d) — claim kapısıyla aynı Classic ödül yüklemi (sunucu).
    /// `false` → "Topla" yerine bağlama yolu. `nil` (eski sunucu) → açık.
    let rewardEligible: Bool?

    /// Hedef tuttu, alınmadı ve sunucu KABUL EDECEK.
    var toplanabilir: Bool { hasMet && !claimed && rewardEligible != false }
    /// Hedef tuttu, alınmadı ama bu hesap toplayamaz → bağlama yolu.
    var baglamaGerekli: Bool { hasMet && !claimed && rewardEligible == false }
}

struct DailyChallengeClaimResult: Decodable, Equatable {
    let success: Bool
    let alreadyClaimed: Bool
    let rewardP1x: Int
    let newP1xBalance: String?
    let reason: String?
}

private struct DailyChallengeStatusWrapper: Decodable {
    let data: DailyChallengeStatus
}

private struct DailyChallengeClaimWrapper: Decodable {
    let data: DailyChallengeClaimResult
}

final class DailyChallengeService {
    static let shared = DailyChallengeService()
    private let client = APIClient()
    private init() {}

    /// GET /daily-challenge/today
    func getToday(bearerToken: String) -> AnyPublisher<DailyChallengeData, APIError> {
        let endpoint = Endpoint(path: "/daily-challenge/today", method: .GET)
        let publisher: AnyPublisher<DailyChallengeWrapper, APIError> = client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    /// GET /daily-challenge/status — user's current chain progress + claim state
    func getStatus(bearerToken: String) -> AnyPublisher<DailyChallengeStatus, APIError> {
        let endpoint = Endpoint(path: "/daily-challenge/status", method: .GET)
        let publisher: AnyPublisher<DailyChallengeStatusWrapper, APIError> = client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    /// POST /daily-challenge/claim — server verifies threshold, grants P1X
    func claim(bearerToken: String) -> AnyPublisher<DailyChallengeClaimResult, APIError> {
        let endpoint = Endpoint(path: "/daily-challenge/claim", method: .POST)
        let publisher: AnyPublisher<DailyChallengeClaimWrapper, APIError> = client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }
}
