import SwiftUI

/// FAZ-2 rewarded-ads placement kimlikleri — backend `AD_PLACEMENTS`'in
/// (caravan.ad-reward.service.ts) iOS AYNASI. `rawValue`, SSV custom_data
/// `userId:<rawValue>` sözleşmesinde birebir kullanılır; backend bu koda göre
/// ödül/cap/suppress uygular. GERÇEK ödül SUNUCU-otoriter (SSV) — istemci
/// sahte değer VAAT ETMEZ (compliance §1.5; anchor-honesty ile aynı çizgi).
///
/// 🔴 ADLAR VAR OLMAYAN MEKANİKLERİ ANLATIYORDU (indeks:3.8b, 2026-09-09).
/// Beş yerleşimin BEŞİ de kodda karşılığı olmayan bir mekaniği adlandırıyordu:
///   · `dailyWheel` → "DAILY SPIN / GÜNLÜK ÇEVİRME": sunucu SABİT 200 Gold
///     veriyor (`daily_wheel: rewardGold: 200, dailyCap: 1`) ve ödül
///     dosyasında tek bir rastgeleci (`Math.random`/`randomInt`) YOK.
///     Çevrilecek çark da çekilecek kura da yok — ikon zaten `gift.fill`.
///   · `rewardDouble` → "DOUBLE UP / İKİYE KATLA": düz 100 Gold; katlanan
///     önceki bir ödül ya da çarpan YOK.
///   · `forgeBoost` → "REFORGE BOOST": Reforge SENKRON bir işlem;
///     `RefinementResult` tipinde tek bir süre/bitiş/cooldown alanı yok.
///     Kısaltılacak saat YOK.
///   · `lfaRevive` / `energyRefill`: revive mekaniği ve enerji sistemi
///     kodda HİÇ yok.
///
/// ⚠ DÜZELTME COPY-ONLY'DİR — eksik mekanik İNŞA EDİLMEDİ. Çark yapmak
/// loot box/gacha yasağını, revive kurmak "LFA MEKANİĞİ DONUK" hükmünü,
/// Reforge'a kısaltılabilir bir bekleme eklemek hem "erteleme kolaylığı
/// satılamaz"ı hem "Quantum Reforge %100 garantili" hattını çiğnerdi.
///
/// ⚠ `rawValue` DİZELERİ DEĞİŞMEDİ ("daily_wheel" · "reward_double" · …):
/// bunlar SSV `custom_data` tel sözleşmesi VE prod `economyMutation.refId`
/// değeridir. Yeniden adlandırmak günlük cap sayımını (`groupBy refId`)
/// sıfırlar → hakkını doldurmuş oyuncu ikinci kez Gold alır = SESSİZ PARA
/// YARATMA. Swift `case` ADI oyuncuya görünmez, tel sözleşmesine girmez;
/// yalnız O düzeltildi. Nöbet: `tools/numbers/reklam_dili_guard.py` (Y6).
enum RewardedPlacement: String, CaseIterable, Identifiable {
    /// Günde 1 — ücretsiz Gold (currency). Eski ad: `dailyWheel` (çark yok).
    case dailyGold = "daily_wheel"
    /// Ek Gold — currency, düz miktar (aboneye kapalı; suppress backend'de).
    /// Eski ad: `rewardDouble` (katlama yok, sabit `rewardGold` düşer).
    case extraGold = "reward_double"
    /// ⛔ PLANLANMIŞ, KURULMAMIŞ: sunucu 0 Gold veriyor ve istemcide
    /// tetikleyen tek bir çağrı yeri YOK (`present(` yalnız RewardedAdsRail'den
    /// gelir, o da yalnız `isShopRail` olanları çizer). Hızlandırılacak bir
    /// Reforge süresi de yok.
    case forgeBoost = "forge_boost"
    /// ⛔ PLANLANMIŞ, KURULMAMIŞ: LFA'da revive mekaniği yok (ve LFA DONUK).
    case lfaRevive = "lfa_revive"
    /// ⛔ PLANLANMIŞ, KURULMAMIŞ: oyunda enerji/stamina sistemi yok.
    case energyRefill = "energy_refill"

    var id: String { rawValue }

    /// Mağaza rayında opt-in "ücretsiz Gold" kartı olarak gösterilir mi?
    /// Yalnız currency ödüllü olanlar. Diğer üçü BAĞLAMSAL tetiklenecekti ama
    /// bugün onları tetikleyen bir bağlam YOK — bu yüzden `false` hem "rayda
    /// değil" hem "hiçbir yerde değil" demek (ölçüldü: sıfır çağrı yeri).
    var isShopRail: Bool {
        switch self {
        case .dailyGold, .extraGold: return true
        case .forgeBoost, .lfaRevive, .energyRefill: return false
        }
    }

    /// 🔴 BAŞLIKLAR HAM İNGİLİZCEYDİ (indeks:3.8, 2026-09-09) — ve hemen
    /// ALTLARINDAKİ `line` ZATEN çeviriliydi. Yani Türkçe oynayan oyuncu tek
    /// kartta İngilizce bir başlık ile Türkçe bir açıklama görüyordu; bu
    /// deponun "karışık dilli tek panel o yüzeyin bütün dürüstlük kredisini
    /// harcar" dersinin tam tarifi (bkz. AppLocale.swift başlığı).
    /// ⚠ T18 — mekaniğin adı tekildir: "Quantum Reforge". Eski varyantlar
    /// ("Forge" · "Quantum Forge" · "Refine") başlığa geri konmaz; bugün bu
    /// yüzeyde Reforge adı HİÇ geçmiyor, çünkü hızlandırılacak süre yok.
    var title: String {
        switch self {
        case .dailyGold: return AppLocale.t("ads.placement.dailyGold.title")
        case .extraGold: return AppLocale.t("ads.placement.extraGold.title")
        // Kurulmamış üçlü ORTAK dizeye bağlanır: var olmayan bir mekaniği
        // adlandıran metin, bugün gösterilemez olsa bile yalandır ve bayrak
        // açıldığı gün oyuncuya basılır. Bir placement gerçekten kurulunca
        // kendi anahtarını alır — nöbet bunu Y6b'de sınar.
        case .forgeBoost, .lfaRevive, .energyRefill:
            return AppLocale.t("ads.placement.unavailable.title")
        }
    }

    /// Kısa açıklama — dürüst, sahte-kıtlık/geri-sayım baskısı YOK, sabit sayı
    /// vaat etmez (gerçek miktar SSV ile sunucudan gelir, bakiyeye yansır).
    var line: String {
        switch self {
        case .dailyGold: return AppLocale.t("ads.dailyGold.line")
        case .extraGold: return AppLocale.t("ads.extraGold.line")
        case .forgeBoost, .lfaRevive, .energyRefill:
            return AppLocale.t("ads.unavailable.line")
        }
    }

    var icon: String {
        switch self {
        // Hediye kutusu — çark DEĞİL. İkon zaten doğruyu söylüyordu, yanlış
        // olan başlıktı.
        case .dailyGold: return "gift.fill"
        case .extraGold: return "arrow.up.circle.fill"
        case .forgeBoost: return "hammer.fill"
        case .lfaRevive: return "bolt.heart.fill"
        case .energyRefill: return "battery.100.bolt"
        }
    }

    /// RDL accent token'ı (yalnız Color.swift token'ları — hardcoded hex yok).
    var accent: Color {
        switch self {
        // GEREK-2685 (MÜHÜR — dokunulmaz): bu placement'ın accent'i brandGold
        // OLAMAZ — ödül reklam izleyerek gelir ama yüzey MAĞAZA rayıdır;
        // altın kazanılanın dili. ⚠ `dailyWheel` → `dailyGold` yeniden
        // adlandırması yalnız ADI değiştirdi; accent brandAmber KALDI.
        case .dailyGold: return .brandAmber
        case .extraGold: return .brandAmber
        case .forgeBoost: return .brandPurple
        case .lfaRevive: return .brandCyan
        case .energyRefill: return .brandGreen
        }
    }
}
