//
//  SeasonService.swift
//  CryptoHighway
//
//  FAZ-3 — Highway Pass (Season / Battle Pass) okuma+claim katmanı.
//  GET  /season/home       → { available, season?, progress?, tiers? }
//  POST /season/claim       → { claimed, alreadyClaimed?, reward? }  body {tier,track}
//  POST /season/claim-all   → { granted: [...] }  (retro-unlock kaskadı)
//
//  Görünürlük ve XP TAMAMEN server-authoritative (SEASON_ENABLED + active +
//  server XP). İstemci yalnız okur ve claim tetikler; sahte değer/ilerleme
//  üretmez. available:false → ekran ve giriş noktaları görünmez (çift karanlık).
//

import Combine
import Foundation

struct SeasonItemDTO: Decodable, Identifiable {
    let itemCode: String
    let quantity: Int
    let level: Int?
    var id: String { "\(itemCode)-\(level ?? 0)" }
}

struct SeasonInfoDTO: Decodable {
    let code: String
    let title: String
    let endsAt: String
    let maxTier: Int
    let xpPerTier: Int
    /// Premium şerit VAR mı — kilitli tier'ların çizilmesi buna bakar.
    let hasPremium: Bool
    /// Premium şerit ŞU AN SATIN ALINABİLİYOR mu (sunucu + kalkan kararı).
    ///
    /// `hasPremium` "tanımlı mı" der; bu "satılıyor mu" der. İkisi aynı şey
    /// değil ve fark PARA YÜZEYİNDE patlıyordu: Sezon 1'in premium ürünü
    /// ASC'de yokken CTA yine çiziliyor, oyuncu Packs sekmesine düşüyor ve
    /// kart orada olmuyordu (kartlar StoreKit ürünü yoksa render edilmiyor).
    /// CTA hiçbir yere çıkmıyordu.
    ///
    /// `nil` = eski sunucu → CTA GÖSTERİLMEZ. Satılabilirliği doğrulayamadan
    /// satış butonu çizmek, bugün kapatılan kırığın ta kendisidir.
    let premiumPurchasable: Bool?
    /// Sezon BİTTİ, ekran arşiv modunda: HXP artık işlemez, yalnız kazanılmış
    /// ama toplanmamış ödüller alınır ("aldığın şerit kapanmaz" sözleşmesi).
    ///
    /// 2026-08-11: backend bu bayrağı gönderiyordu ama iOS DTO'sunda ALAN YOKTU
    /// → hiç okunmuyordu; arşiv modunda ekran hâlâ "ilerleme" dili konuşuyordu.
    /// Opsiyonel: eski backend'e karşı çözümleme kırılmaz.
    let archived: Bool?
}

/// Geçmiş sezonlarda BEKLEYEN ödül girişi (backend `pendingArchives`).
///
/// Neden var: `getSeasonHome` aktif sezonu gösterir; Sezon 2 başladığı an
/// Sezon 1'in toplanmamış ödülleri ekrandan kaybolurdu. Claim çalışıyor ama
/// oyuncunun o kademeleri GÖREBİLECEĞİ yol yoktu.
struct SeasonArchiveDTO: Decodable, Identifiable {
    let id: String
    let code: String
    let title: String
    let endsAt: String
    let claimableCount: Int
}

struct SeasonProgressDTO: Decodable {
    let xp: Int
    let tier: Int
    let premium: Bool
    let xpIntoTier: Int
    let xpForNextTier: Int
}

struct SeasonTierDTO: Decodable, Identifiable {
    let tier: Int
    let track: String        // "FREE" | "PREMIUM"
    let deltaGold: Int
    let items: [SeasonItemDTO]
    let label: String?
    let claimed: Bool
    let claimable: Bool
    var id: String { "\(tier):\(track)" }
}

struct SeasonHomeData: Decodable {
    let available: Bool
    let season: SeasonInfoDTO?
    let progress: SeasonProgressDTO?
    let tiers: [SeasonTierDTO]?
    /// Yalnız GERÇEKTEN toplanacak ödülü olan geçmiş sezonlar gelir —
    /// boş bir arşiv girişi ölü buton olurdu. Alan yoksa/boşsa hiç çizilmez.
    let pendingArchives: [SeasonArchiveDTO]?

    /// GEREK-1076 — bu hesap sezon ödülünü TOPLAYABİLİR Mİ (2026-08-23).
    ///
    /// `false` → misafir, ya da bağlanmış-ama-doğrulanmamış hesap. Sunucu
    /// `claimReward`ı zaten 403 `ACCOUNT_LINK_REQUIRED` ile kapatıyor;
    /// eksik olan ÖNCEDEN SÖYLEMEKTİ. Ölçülen hâl: misafir şeridi görüyor,
    /// HXP kazanıyor, kademe ilerliyor ve **ancak claim'e bastığında**
    /// duvara çarpıyordu. Emek harcandıktan SONRA söylemek, hiç
    /// söylememenin pahalı biçimidir — kaybedilen ödül değil, o ödüle
    /// harcanan ZAMANDIR.
    ///
    /// ⚠ İSTEMCİ BU KARARI TÜRETEMEZ: `linkedAt` bu modelde yok ve olsaydı
    /// bile kural iki yerde yazılmış olurdu, biri değişince öteki yalan
    /// söylerdi. Karar sunucunun; burası yalnız okur.
    ///
    /// Opsiyonel: eski sunucu sürümüne karşı çözümleme kırılmasın. `nil`
    /// → **uygun varsayılır** (regresyon yok); uyarı yalnız açık `false`ta
    /// çizilir. *Bilinmeyeni kısıt saymak, bilmeyen oyuncuyu cezalandırırdı.*
    let rewardEligible: Bool?
}

struct SeasonHomeResponse: Decodable { let data: SeasonHomeData }

struct SeasonClaimBody: Encodable {
    let tier: Int
    let track: String
}

struct SeasonRewardDTO: Decodable {
    let deltaGold: Int
    let items: [SeasonItemDTO]
}

struct SeasonClaimData: Decodable {
    let claimed: Bool
    let alreadyClaimed: Bool?
    let tier: Int?
    let track: String?
    let reward: SeasonRewardDTO?
}

struct SeasonClaimResponse: Decodable { let data: SeasonClaimData }

struct SeasonClaimAllData: Decodable { let granted: [SeasonClaimData] }
struct SeasonClaimAllResponse: Decodable { let data: SeasonClaimAllData }

final class SeasonService {
    static let shared = SeasonService()
    private let client = APIClient()
    private init() {}

    /// GET /season/home
    func getHome(bearerToken: String) -> AnyPublisher<SeasonHomeResponse, APIError> {
        let endpoint = Endpoint(path: "/season/home", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// POST /season/claim
    func claim(tier: Int, track: String, bearerToken: String)
        -> AnyPublisher<SeasonClaimResponse, APIError>
    {
        let endpoint = Endpoint(path: "/season/claim", method: .POST)
        return client.send(
            endpoint,
            body: SeasonClaimBody(tier: tier, track: track),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// POST /season/claim-all — retro-unlock kaskadı.
    func claimAll(bearerToken: String) -> AnyPublisher<SeasonClaimAllResponse, APIError> {
        let endpoint = Endpoint(path: "/season/claim-all", method: .POST)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
