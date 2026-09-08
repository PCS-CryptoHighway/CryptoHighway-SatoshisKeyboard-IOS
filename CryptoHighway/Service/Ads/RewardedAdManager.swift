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

    /// Sunucunun placement hükmü (`GET /caravan/ad-reward/status`).
    ///
    /// 🔴 2026-09-08'e kadar BU ALAN YOKTU ve kart yalnız bayrak + SDK
    /// hazırlığına bakılarak çiziliyordu. Sunucu ucu (BLOKER-3) kuruluydu,
    /// istemci onu HİÇ sormuyordu — ölçüldü: iOS'ta çağrı SIFIR.
    /// Sonuç: günlük hakkını doldurmuş oyuncu ve `subscriberSuppressed` bir
    /// placement'ta ABONE oyuncu, kartı görüyor, reklamı sonuna kadar
    /// izliyor ve HİÇBİR ŞEY almıyordu.
    ///
    /// `nil` = HENÜZ SORULMADI ⇒ kart çizilmez. Sunucunun kendi sözleşmesi:
    /// *"cevap gelmezse KART RENDER EDİLMEZ. Sayı uydurmak yasak, susmak
    /// serbest."* Fail-closed; boş sözlük de aynı anlama gelir.
    @Published private(set) var sunucuDurumu: [String: AdPlacementStatus]?

    private var durumIptali: AnyCancellable?

    private init() {}

    private var flagOn: Bool { RemoteConfigManager.shared.isEnabled(flagKey) }

    /// Flag + loader durumuna göre hazır placement listesini yeniden hesaplar.
    /// Yüzeyler `.onAppear`'da çağırır; SDK adaptörü preload sonrası da çağırabilir.
    func refreshAvailability() {
        if flagOn { sunucuDurumunuTazele() }
        let ready: [RewardedPlacement] = flagOn
            ? RewardedPlacement.allCases.filter {
                $0.isShopRail && loader.isReady(for: $0) && sunucuIzinVeriyor($0)
            }
            : []
        // Görünürlüğü önden ısıtmak için hazır olmayanları da preload'a ver.
        if flagOn {
            for p in RewardedPlacement.allCases where p.isShopRail && !loader.isReady(for: p) {
                loader.preload(p)
            }
        }
        readyShopPlacements = ready
    }

    /// Sunucu bu placement'a BUGÜN izin veriyor mu.
    ///
    /// Kural İSTEMCİDE YENİDEN HESAPLANMAZ: `available` alanı sunucudan
    /// olduğu gibi okunur (`remainingToday > 0 && !suppressed`). Aynı kuralı
    /// iki yerde yazmak, birinin sessizce bayatlaması demektir.
    /// Durum henüz gelmediyse cevap HAYIR — susmak, tutulmayacak bir söz
    /// vermekten ucuzdur.
    private func sunucuIzinVeriyor(_ placement: RewardedPlacement) -> Bool {
        guard let sunucuDurumu else { return false }
        return sunucuDurumu[placement.rawValue]?.available == true
    }

    /// Sunucu hükmünü tazeler. Uçuşta bir istek varken ikincisi açılmaz.
    private func sunucuDurumunuTazele() {
        guard durumIptali == nil else { return }
        durumIptali = FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                AdRewardStatusService.shared.getStatus(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.durumIptali = nil
                    if case .failure = completion {
                        // Sessiz no-op DEĞİL: durum SIFIRLANIR, yani ray
                        // kapanır. Bayat bir "available" ile kart çizmek,
                        // oyuncuya tutulmayacak bir söz vermektir.
                        self?.sunucuDurumu = nil
                    }
                },
                receiveValue: { [weak self] cevap in
                    guard let self else { return }
                    let liste = cevap.data ?? []
                    self.sunucuDurumu = Dictionary(
                        uniqueKeysWithValues: liste.map { ($0.code, $0) })
                    // Hüküm değişmiş olabilir → görünürlüğü yeniden hesapla.
                    // (Bu çağrı `sunucuDurumunuTazele`ye GERİ DÖNMEZ: uçuşta
                    //  istek yok, ama `sunucuDurumu` artık dolu.)
                    let hazir: [RewardedPlacement] = self.flagOn
                        ? RewardedPlacement.allCases.filter {
                            $0.isShopRail && self.loader.isReady(for: $0)
                                && self.sunucuIzinVeriyor($0)
                        }
                        : []
                    self.readyShopPlacements = hazir
                }
            )
    }

    /// Bu placement şu an gösterilebilir mi (bağlamsal tetikleyiciler için de).
    func canPresent(_ placement: RewardedPlacement) -> Bool {
        flagOn && loader.isReady(for: placement) && sunucuIzinVeriyor(placement)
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
            // 🔴 TAÇ TÖRENİ BURADAN SÖKÜLDÜ (2026-09-08, ADIM 0 · kalem 0.4).
            //
            // Eskiden bu dal `.purchaseAscension` post'unu KOŞULSUZ atıyordu:
            // izleme bitti = taç. Ama ödül burada DOĞMAZ — sunucuda doğar ve
            // üç kapıdan geçer (SSV doğrulaması · günlük hak · abone
            // bastırma). Yani hakkı dolmuş ya da bastırılmış bir oyuncu
            // reklamı sonuna kadar izleyip TAÇ görüyor, bakiyesi ise
            // kıpırdamıyordu. Ödülden önce atılan kutlama kanıtlanmış bir
            // yalandır (Ç12: "Kutlama = bakiye deltası").
            //
            // Tören artık `onReward` sahibinde: bakiyeyi ÖNCE okur, tazeler,
            // GERÇEKTEN arttıysa töreni orada atar. Tek kural, tek sahip —
            // ve sahibi bakiyeyi gören taraftır.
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
