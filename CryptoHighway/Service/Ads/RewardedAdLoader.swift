import Foundation

/// Bir ödüllü reklam gösteriminin sonucu.
enum RewardedAdOutcome {
    /// Kullanıcı reklamı sonuna kadar izledi → ödül HAK EDİLDİ. (Gerçek Gold/etki
    /// SUNUCUDAN SSV ile düşer; bu yalnız "izleme tamamlandı" sinyalidir.)
    case rewarded
    /// Kullanıcı reklamı erken kapattı — ödül yok.
    case dismissed
    /// Gösterilecek hazır reklam yok (SDK bağlı değil / envanter boş).
    case unavailable
    /// Yükleme/gösterme hatası.
    case failed(String)
}

/// SDK-agnostik ödüllü reklam yükleyici sözleşmesi.
///
/// GERÇEK implementasyon (GoogleMobileAds `GADRewardedAd`) bir KULLANICI adımıdır:
///   1. AdMob hesabı + ad unit ID'leri + SSV callback URL kaydı,
///   2. Xcode'a GoogleMobileAds SPM paketi + `App Tracking Transparency` / UMP
///      consent akışı,
///   3. Bu protokolü saran bir `GADRewardedAdLoader` sınıfı; `present`'te
///      `GADServerSideVerificationOptions().customRewardString = customData`
///      set edilir (custom_data = `userId:placement`).
/// Sonra `RewardedAdManager.shared.loader = GADRewardedAdLoader()` ile takılır.
///
/// SDK bağlı DEĞİLKEN proje `StubRewardedAdLoader` ile derlenir (her şey
/// `.unavailable` → ray/kartlar görünmez; çifte karanlık: ayrıca
/// `REMOTE_CONFIG` `REWARDED_ADS_ENABLED` flag'i).
protocol RewardedAdLoader: AnyObject {
    /// Bu placement için gösterime hazır reklam var mı.
    func isReady(for placement: RewardedPlacement) -> Bool

    /// Reklamı önceden yükle (opsiyonel; SDK adaptörü doldurur, stub no-op).
    func preload(_ placement: RewardedPlacement)

    /// Reklamı göster. `customData` (`userId:placement`) SSV'ye yazılır ki
    /// sunucu ödülü doğru kullanıcı+placement'a bağlasın. Tamamlanınca
    /// `completion` ana thread'de çağrılmayabilir — çağıran main'e taşır.
    func present(
        _ placement: RewardedPlacement,
        customData: String,
        completion: @escaping (RewardedAdOutcome) -> Void
    )
}

/// SDK yokken derlenen no-op yükleyici — her zaman `.unavailable`.
/// Gerçek reklamları etkinleştirmek için GoogleMobileAds adaptörüyle değiştir
/// (bkz. `RewardedAdLoader` doküman başlığı).
final class StubRewardedAdLoader: RewardedAdLoader {
    func isReady(for placement: RewardedPlacement) -> Bool { false }

    func preload(_ placement: RewardedPlacement) { /* SDK yok — no-op */ }

    func present(
        _ placement: RewardedPlacement,
        customData: String,
        completion: @escaping (RewardedAdOutcome) -> Void
    ) {
        completion(.unavailable)
    }
}
