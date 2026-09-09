import SwiftUI

/// FAZ-2 rewarded-ads placement kimlikleri — backend `AD_PLACEMENTS`'in
/// (caravan.ad-reward.service.ts) iOS AYNASI. `rawValue`, SSV custom_data
/// `userId:<rawValue>` sözleşmesinde birebir kullanılır; backend bu koda göre
/// ödül/cap/suppress uygular. GERÇEK ödül SUNUCU-otoriter (SSV) — istemci
/// sahte değer VAAT ETMEZ (compliance §1.5; anchor-honesty ile aynı çizgi).
enum RewardedPlacement: String, CaseIterable, Identifiable {
    /// Günde 1 — ücretsiz Gold (currency).
    case dailyWheel = "daily_wheel"
    /// Bir ödülü katla — currency (aboneye kapalı; suppress backend'de).
    case rewardDouble = "reward_double"
    /// Forge hızlandırma — gameplay-only (currency YOK; etki client SDK callback'inde).
    case forgeBoost = "forge_boost"
    /// LFA ikinci nefes — gameplay-only.
    case lfaRevive = "lfa_revive"
    /// Enerji tazeleme — gameplay-only.
    case energyRefill = "energy_refill"

    var id: String { rawValue }

    /// Mağaza rayında opt-in "ücretsiz Gold" kartı olarak gösterilir mi?
    /// Yalnız currency ödüllü olanlar; gameplay-only placement'lar BAĞLAMSAL
    /// tetiklenir (forge/lfa/energy anında), kalıcı rayda değil.
    var isShopRail: Bool {
        switch self {
        case .dailyWheel, .rewardDouble: return true
        case .forgeBoost, .lfaRevive, .energyRefill: return false
        }
    }

    /// 🔴 BAŞLIKLAR HAM İNGİLİZCEYDİ (indeks:3.8, 2026-09-09) — ve hemen
    /// ALTLARINDAKİ `line` ZATEN çeviriliydi. Yani Türkçe oynayan oyuncu tek
    /// kartta İngilizce bir başlık ile Türkçe bir açıklama görüyordu; bu
    /// deponun "karışık dilli tek panel o yüzeyin bütün dürüstlük kredisini
    /// harcar" dersinin tam tarifi (bkz. AppLocale.swift başlığı).
    /// ⚠ `FORGE BOOST` → `REFORGE BOOST`: T18 mekaniğin adını tekilleştirdi
    /// ("Onun ismi Quantum Reforge"); "Forge" eski varyanttır.
    var title: String {
        switch self {
        case .dailyWheel: return AppLocale.t("ads.placement.wheel.title")
        case .rewardDouble: return AppLocale.t("ads.placement.double.title")
        case .forgeBoost: return AppLocale.t("ads.placement.forge.title")
        case .lfaRevive: return AppLocale.t("ads.placement.revive.title")
        case .energyRefill: return AppLocale.t("ads.placement.refill.title")
        }
    }

    /// Kısa açıklama — dürüst, sahte-kıtlık/geri-sayım baskısı YOK, sabit sayı
    /// vaat etmez (gerçek miktar SSV ile sunucudan gelir, bakiyeye yansır).
    var line: String {
        switch self {
        case .dailyWheel: return AppLocale.t("ads.wheel.line")
        case .rewardDouble: return AppLocale.t("ads.double.line")
        case .forgeBoost: return AppLocale.t("ads.forge.line")
        case .lfaRevive: return AppLocale.t("ads.revive.line")
        case .energyRefill: return AppLocale.t("ads.energy.line")
        }
    }

    var icon: String {
        switch self {
        case .dailyWheel: return "gift.fill"
        case .rewardDouble: return "arrow.up.circle.fill"
        case .forgeBoost: return "hammer.fill"
        case .lfaRevive: return "bolt.heart.fill"
        case .energyRefill: return "battery.100.bolt"
        }
    }

    /// RDL accent token'ı (yalnız Color.swift token'ları — hardcoded hex yok).
    var accent: Color {
        switch self {
        // GEREK-2685: dailyWheel.accent brandGold OLAMAZ — ödül reklam
        // izleyerek gelir ama yüzey MAĞAZA rayıdır; altın kazanılanın dili.
        case .dailyWheel: return .brandAmber
        case .rewardDouble: return .brandAmber
        case .forgeBoost: return .brandPurple
        case .lfaRevive: return .brandCyan
        case .energyRefill: return .brandGreen
        }
    }
}
