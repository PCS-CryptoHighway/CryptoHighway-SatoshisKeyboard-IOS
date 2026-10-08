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
    /// KARAR 53 (d) — kazanılmış, alınmamış AMA bu hesapta kapısı kapalı
    /// (FREE: Apple/Google bağlaması yok · PREMIUM: kalıcı hesap yok).
    /// Sunucu bunu `rewardEligible`/`premiumRewardEligible` ile AYNI yüklemden
    /// türetir (`season.service.ts` › `getSeasonHome`); istemci türetmez.
    /// Opsiyonel: eski sunucuda alan yok → `nil` = kapı açık (regresyon yok).
    let linkRequired: Bool?
    var id: String { "\(tier):\(track)" }

    /// Sunucunun KABUL EDECEĞİ toplama: reddedilecek "Topla" çizilmez
    /// (KARAR 53 d). `claimable` ilerlemeyi söyler, bu ise kapıyı da.
    var toplanabilir: Bool { claimable && linkRequired != true }
    /// Kazanıldı, kapı kapalı → düğüm "Topla" değil bağlama yolu çizer.
    var baglamaGerekli: Bool { claimable && linkRequired == true }
}

/// 🔴 GÜNLÜK HXP KOTASI — SUNUCUNUN CANLI SAYACI (2026-09-10).
///
/// ═══ NEYİ KAPATIYOR ═════════════════════════════════════════════════════
/// Sunucu `tickSeasonXp` içinde günlük tavanı SESSİZCE uyguluyordu
/// (`if (used >= cfg.dailyCap) return;`). Oyuncu 50. Omegatsu'dan sonra tam
/// aynı emeği veriyor, **0 HXP** alıyor ve bunu öğrenebileceği hiçbir yüzey
/// yoktu. Kaybedilen ödül değil, o ödüle harcanan ZAMANDIR.
///
/// ═══ VE KURAL İKİ YERDEYDİ ══════════════════════════════════════════════
/// `HighwayPassView.hxpSources` aynı tabloyu (100/1 · 20/50 · 30/30 · 40/25 ·
/// 25/10) ELLE ikinci kez yazıyordu. İki kopya iki gerçeğe ayrışır ve
/// ayrıştığında hangisinin yalan söylediği görünmez. Artık tek kaynak
/// sunucunun `XP_CONFIG` tablosu — **istemci HESAPLAMAZ, OKUR.**
///
/// ⚠ `xp` FİİLEN ÖDENEN değerdir: DOUBLE_YIELD açıkken sunucu 2× ödüyor ve
/// bu alan 2×'i İÇERİR. İstemci çarpanı kendi uygulamaz — yalnız
/// `SeasonHomeData.doubleYield` ile ETİKETLER.
struct SeasonQuotaDTO: Decodable, Identifiable {
    /// LOGIN | OMEGATSU_COMPLETE | LFA_DROP | TRADE_COMPLETE | FIGHTARENA_BOUT
    let metric: String
    /// Bugün bu eylemin fiilen ödediği HXP (DOUBLE_YIELD dahil).
    let xp: Int
    let dailyCap: Int
    /// Bugün kaç kez sayıldı (sunucu cap'e kırpar — "52/50" gösterilmez).
    let used: Int
    /// 0 ⇒ bugünün kotası doldu: emek HXP'ye dönmüyor, oyuncuya SÖYLENİR.
    let remaining: Int
    var id: String { metric }

    var dolu: Bool { remaining <= 0 }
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

    /// PREMIUM şerit toplanabilir mi (KARAR 53 c — ödenmiş değer, kalıcı
    /// hesap yeter). FREE'nin kapısı `rewardEligible`; düğüm başına cevap
    /// `SeasonTierDTO.linkRequired`. Yalnız okunur, istemci türetmez.
    let premiumRewardEligible: Bool?

    /// Bugünün HXP kota tablosu — sunucunun `XP_CONFIG`inden TÜRETİLİR.
    ///
    /// Opsiyonel, çünkü ARŞİV sezonunda sunucu bu alanı HİÇ göndermez
    /// (bitmiş sezonda HXP işlemez; "kalan 50" ölü bir vaat olurdu). Eski
    /// sunucu sürümünde de `nil` gelir → kart HİÇ çizilmez.
    ///
    /// ⚠ `nil` iken ELLE YAZILMIŞ bir tabloya DÜŞÜLMEZ. Düşmek, kapatılan
    /// kusurun ta kendisini geri getirirdi: yanlış sayı gösteren bir kart,
    /// hiç kart olmamasından KÖTÜDÜR.
    let dailyQuota: [SeasonQuotaDTO]?

    /// Bugün DOUBLE_YIELD açık mı — `dailyQuota[].xp` zaten 2× İÇERİR.
    /// Bu bayrak yalnız ROZET içindir, hesap için değil.
    let doubleYield: Bool?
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
