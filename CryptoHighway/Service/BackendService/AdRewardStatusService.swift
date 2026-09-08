//
//  AdRewardStatusService.swift
//  CryptoHighway
//
//  2026-09-08 — indeks:3.0 / ADIM 0 kalem 0.4 (BLOKER-3'ün iOS ucu)
//

import Combine
import Foundation

/// `GET /caravan/ad-reward/status` — reklam rayının KART SÖZLEŞMESİ.
///
/// ═══ NİYE VAR ═══════════════════════════════════════════════════════════
/// 🔴 SUNUCU UCU KURULUYDU, İSTEMCİ HİÇ SORMUYORDU. Ölçüldü (2026-09-08):
/// `caravan.route.ts:24` bu rotayı yayınlıyor ve `getAdPlacementStatuses`
/// grant yolunun kullandığı kapıların AYNISINI okuyor (günlük hak + abone
/// bastırma). iOS tarafında çağrı sayısı: **SIFIR**.
///
/// Sonuç canlıydı: `RewardedAdManager.refreshAvailability()` yalnız
/// `ADS_ENABLED` bayrağına ve SDK'nın `isReady`ine bakıyordu. Yani
///   · günlük hakkını doldurmuş oyuncu,
///   · `subscriberSuppressed` bir placement'ta ABONE oyuncu
/// kartı GÖRÜYOR, reklamı sonuna kadar İZLİYOR ve **hiçbir şey almıyordu** —
/// üstelik istemci ona bir TAÇ TÖRENİ atıyordu. Oyuncu dikkatini veriyor,
/// karşılığında bir kutlama alıyor ve bakiyesi kıpırdamıyor.
///
/// ═══ SÖZLEŞME (sunucunun kendi cümlesi, birebir) ════════════════════════
/// *"İstemci sözleşmesi: cevap gelmezse KART RENDER EDİLMEZ. Sayı uydurmak
/// yasak, susmak serbest."*
///
/// Bu yüzden bu servis bir varsayılan ÜRETMEZ: hata/boş cevap durumunda
/// çağıran taraf listeyi BOŞ kabul eder (fail-closed). Karanlık kalmak,
/// tutulmayacak bir söz vermekten ucuzdur.
struct AdPlacementStatus: Decodable, Identifiable {
    /// Sunucudaki `AD_PLACEMENTS` kodu — `RewardedPlacement.rawValue` ile
    /// BİREBİR aynı sözleşme (`daily_wheel`, `reward_double`, …).
    let code: String
    let rewardGold: Int
    let dailyCap: Int
    let usedToday: Int
    let remainingToday: Int
    let suppressed: Bool
    /// Sunucunun hükmü: `remainingToday > 0 && !suppressed`. İstemci bunu
    /// YENİDEN HESAPLAMAZ — kural iki yerde yaşarsa biri bayatlar.
    let available: Bool

    var id: String { code }
}

struct AdRewardStatusResponse: Decodable {
    let data: [AdPlacementStatus]?
}

final class AdRewardStatusService {
    static let shared = AdRewardStatusService()
    private let client = APIClient()
    private init() {}

    func getStatus(bearerToken: String) -> AnyPublisher<AdRewardStatusResponse, APIError> {
        let endpoint = Endpoint(path: "/caravan/ad-reward/status", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
