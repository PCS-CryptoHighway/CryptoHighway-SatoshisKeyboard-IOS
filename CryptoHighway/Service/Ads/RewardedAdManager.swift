import Foundation
import Combine

/// FAZ-2 rewarded-ads istemci koordinatörü — SDK-agnostik. Flag + loader
/// hazırlığına göre hangi placement'ların gösterilebilir olduğunu yayınlar;
/// gösterimi tetikler; ödül sinyalinde ses/haptic + bakiye tazeleme akışını
/// yönetir. Ödülün KENDİSİ sunucu-otoriter (SSV) — istemci Gold basmaz.
///
/// Karanlık: `RemoteConfigManager` `ADS_ENABLED` KAPALIYKEN (veya SDK
/// bağlı değilken → `StubRewardedAdLoader`) `readyShopPlacements` daima boş →
/// hiçbir yüzey render etmez.
@MainActor
final class RewardedAdManager: ObservableObject {
    static let shared = RewardedAdManager()

    /// SDK adaptörü buraya takılır (KULLANICI adımı). Default: no-op stub.
    var loader: RewardedAdLoader = StubRewardedAdLoader()

    /// Mağaza rayında gösterilebilir currency placement'ları (flag açık + hazır).
    @Published private(set) var readyShopPlacements: [RewardedPlacement] = []

    /// SİNYAL AĞI adım 9 (2026-08-08): anahtar `ADS_ENABLED` — sunucunun
    /// seed'lediği gerçek flag (feature-flag.service.ts PHASE_FLAG_SEED).
    /// Eski değer `REWARDED_ADS_ENABLED` sunucuda HİÇ VAR OLMADI; bilinmeyen
    /// anahtar false döndüğü için davranış bugüne dek aynıydı ama istemci
    /// KALICI karanlıktı — ops flag'i açsa bile bu yüzey asla uyanmazdı.
    /// Sunucu anahtarı DB'de seed'li olduğundan değişen taraf istemcidir.
    /// Flag kapalı kalır; açılış ayrı karar (runbook).
    private let flagKey = "ADS_ENABLED"

    private init() {}

    private var flagOn: Bool { RemoteConfigManager.shared.isEnabled(flagKey) }

    /// Flag + loader durumuna göre hazır placement listesini yeniden hesaplar.
    /// Yüzeyler `.onAppear`'da çağırır; SDK adaptörü preload sonrası da çağırabilir.
    func refreshAvailability() {
        let ready: [RewardedPlacement] = flagOn
            ? RewardedPlacement.allCases.filter { $0.isShopRail && loader.isReady(for: $0) }
            : []
        // Görünürlüğü önden ısıtmak için hazır olmayanları da preload'a ver.
        if flagOn {
            for p in RewardedPlacement.allCases where p.isShopRail && !loader.isReady(for: p) {
                loader.preload(p)
            }
        }
        readyShopPlacements = ready
    }

    /// Bu placement şu an gösterilebilir mi (bağlamsal tetikleyiciler için de).
    func canPresent(_ placement: RewardedPlacement) -> Bool {
        flagOn && loader.isReady(for: placement)
    }

    /// Reklamı göster. Tamamlanınca (izleme bitti) ödül SUNUCUDAN (SSV) düşer;
    /// `onReward` istemci bakiyesini tazeler (Gold cüzdanda görünür).
    func present(_ placement: RewardedPlacement, onReward: @escaping () -> Void) {
        guard canPresent(placement),
              let uid = FirebaseAuthService.shared.currentUser?.uid
        else { return }

        let customData = "\(uid):\(placement.rawValue)"
        loader.present(placement, customData: customData) { [weak self] outcome in
            // Loader completion'ı herhangi bir thread'de gelebilir → main-actor'a taşı.
            Task { @MainActor in
                self?.handle(outcome, placement: placement, onReward: onReward)
            }
        }
    }

    private func handle(
        _ outcome: RewardedAdOutcome,
        placement: RewardedPlacement,
        onReward: () -> Void
    ) {
        switch outcome {
        case .rewarded:
            // MONEY IN — Ryu: ad tamamlanma (gerçekleşmiş reklam geliri + sonraki-
            // ödül dönüş döngüsü) düz .win yerine rank-0 TAÇ TÖRENİ (en hafif: 16
            // ışın, 2.5s). Ses/haptik host'ta (worn.sting) → yerel .win kaldırıldı
            // (çift ses yok). accentHex worn doktrin ya da amber — placement accent'i
            // (dailyWheel = brandGold) KULLANILMAZ (brandGold earned-only). Virtual.
            let wornHex = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accentHex ?? "F59E0B"
            NotificationCenter.default.post(
                name: .purchaseAscension,
                object: PurchaseAscensionPayload(
                    title: AppLocale.t("ads.tribute.title"),
                    subtitle: AppLocale.t("ads.tribute.sub"),
                    accentHex: wornHex,
                    rank: 0
                )
            )
            AnalyticsManager.shared.track(
                "rewarded_ad_completed",
                props: ["placement": placement.rawValue]
            )
            onReward()
        case .dismissed:
            AnalyticsManager.shared.track(
                "rewarded_ad_dismissed",
                props: ["placement": placement.rawValue]
            )
        case .unavailable, .failed:
            break
        }
        // Sonraki gösterim için önceden yükle + görünürlüğü güncelle.
        loader.preload(placement)
        refreshAvailability()
    }
}
