//
//  AnimationTokens.swift
//  CryptoHighway
//
//  Maximinimalist Animation Language
//  -----------------------------------
//  Tek bir tasarım dili: max dopamin + minimal noise. Her etkileşim "kayda
//  alındı" hissi vermeli ama yeni overlay screen yok, particle bombardımanı
//  yok, sürekli repeat-forever yok, SFX gürültüsü yok. Mevcut UI elementlerinin
//  KENDİSİ nefes alır — yeni element yerine.
//
//  Mevcut 14 popup (Achievement, PnL, ItemDrop, Forge, Onegetsu, Slash,
//  DamageBurst, Streak, Toast vb.) scattered spring değerleri kullanıyor
//  (response 0.16–0.55, damping 0.4–0.9). Bu dosya **3 spring + 3 easing +
//  3 glow + 4 feedback level** tanımlayarak tutarlı bir dile geçirir. Yeni
//  patternler bu tokenlerden türetilir; mevcut patternler opsiyonel olarak
//  refactor edilebilir.
//

import SwiftUI

// MARK: - Animation curves

enum Anim {
    /// Tab tap, button feedback. Hızlı geri yaylanma; kullanıcı dokunduğunu
    /// hisseder ama animasyon yorucu değil.
    static let microPop = Animation.spring(response: 0.18, dampingFraction: 0.55)

    /// Celebration default (achievement unlock, drop reveal, profit close).
    /// Mevcut AchievementCelebration ve ItemDrop patternlerinin median değeri.
    static let popSpring = Animation.spring(response: 0.35, dampingFraction: 0.70)

    /// UI state transition (toast slide, panel reveal, sheet present).
    /// Daha yumuşak — bilgilendirici, dramatik değil.
    static let subtleSpring = Animation.spring(response: 0.45, dampingFraction: 0.78)

    /// Color transition, flash peak/fade, micro glow on/off.
    /// Instant flip'in yerini alır.
    static let quickFade = Animation.easeOut(duration: 0.18)

    /// Dismiss, exit, overlay fade-out.
    static let medExit = Animation.easeOut(duration: 0.25)

    /// Orchestrated entry (multi-stage reveal, ring trim, text fade-in).
    static let slowReveal = Animation.easeOut(duration: 0.45)
}

// MARK: - Glow specs

struct GlowSpec {
    let color: Color
    let radius: CGFloat
    let opacity: Double

    func shadow<S: ShapeStyle>(over content: S) -> some View {
        Color.clear
            .background(content)
            .shadow(color: color.opacity(opacity), radius: radius)
    }
}

enum Glow {
    /// Tab icon halo, hairline accent. En sade, neredeyse görünmez.
    static let micro = GlowSpec(color: Color(hex: "2DD4A8"), radius: 4, opacity: 0.40)

    /// Card chrome on important state (position open success, leaderboard rank-up).
    static let med = GlowSpec(color: Color(hex: "2DD4A8"), radius: 12, opacity: 0.50)

    /// Celebration peak (Primal drop, massive PnL). Mevcut AchievementCelebration
    /// shadow'u ile aynı seviye.
    static let hero = GlowSpec(color: Color(hex: "2DD4A8"), radius: 22, opacity: 0.70)
}

// MARK: - Feedback level (haptic + SFX intent)

/// User'ın hissedeceği etkileşim ağırlığı. Her seviye haptic + SFX kombinasyonuna
/// haritalanır; uygulama sırasında `play(_:)` modifier'ı ile çağrılır.
///
/// **Tasarım kuralı:** Aynı ağırlık her yerde aynı haptic+SFX'i tetikler. Tab
/// tap her yerde `.acknowledge`, position close profit her yerde `.win`.
enum FeedbackLevel {
    /// Mikro bilgi (tab tap, scroll snap). Light haptic, SFX yok.
    case acknowledge
    /// Bilinçli aksiyon (double-tap, mode toggle). Medium haptic + .tap SFX.
    case medium
    /// Başarı (position close profit, achievement). SuccessPop + .success SFX.
    case win
    /// Nadir/yüksek değer (Primal drop, massive PnL). Heavy + .rare SFX.
    case rare
}
