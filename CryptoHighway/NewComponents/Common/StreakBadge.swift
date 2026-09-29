//
//  StreakBadge.swift
//  CryptoHighway
//
//  2026-05-05 — Streak day-count → tier badge mapping. User uploaded 7
//  Rank-tier SVGs (Rank1..Rank76-100); kullanıcının streak günü uzadıkça
//  daha üst tier badge gösteriyoruz. Visual proof of consistency.
//
//  Mapping (more streak = better badge) — 2026-05-05 user spec:
//    Rank 1 = 1280 days (subscription DIŞI gerçek streak hedefi).
//    İç eşikler milestone-aligned: hafta / ay / çeyrek / yıl / 2 yıl.
//
//    0-6 days       → T7  (Rank76-100) — entry, ilk hafta
//    7-29 days      → T6  (Rank26-75)  — 1 week consistency
//    30-89 days     → T5  (Rank11-25)  — 1 month, habit forming
//    90-364 days    → T4  (Rank6-10)   — 1 quarter, discipline
//    365-729 days   → T3  (Rank3-5)    — 1 year, committed
//    730-1279 days  → T2  (Rank2)      — 2 years, veteran
//    1280+ days     → T1  (Rank1)      — legendary (~3.5 yıl)
//

import SwiftUI

enum StreakTier: Int, CaseIterable {
    case t1 = 1   // 76+ days        — legendary
    case t2       // 26-75 days
    case t3       // 11-25 days
    case t4       // 6-10 days
    case t5       // 3-5 days
    case t6       // 2 days
    case t7       // 0-1 days        — entry

    /// Asset catalog name (Assets.xcassets/StreakBadgeT{N}.imageset).
    var assetName: String { "StreakBadgeT\(rawValue)" }

    /// Tier akışkan rengini accent için döndürür — text/glow uyumu için.
    var accentColor: Color {
        switch self {
        case .t1: return Color.brandAmber  // amber/gold — legendary
        case .t2: return Color.brandAmberBright  // bright amber
        case .t3: return Color.tierPro  // violet — rare
        case .t4: return Color.brandPurple  // purple
        case .t5: return Color.brandBlue  // sky — uncommon
        case .t6: return Color.brandCyan  // cyan — common
        case .t7: return Color.brandMuted  // slate — entry
        }
    }

    /// KANONİK STREAK MERDİVENİ — tek kaynak.
    ///
    /// 2026-08-11: oyunda BEŞ ayrı streak merdiveni dolaşıyordu
    /// (StreakHubView'da iki kez [7,30,100,316,640,1000]; StreakTier yorumunda
    /// bayat [2,3,6,11,26,76]; "Streak Frames" [0,316,640,1000]). 316/640
    /// aslında `signalLevel`in eşikleridir ve signalLevel LFA'ya HİÇ dokunmaz —
    /// yani kutlamalar kozmetik bir merdiveni kutluyordu.
    /// Kanonik olan budur: The Reader'ın 2026-05-05 yazılı spec'i, `forStreak`
    /// canlı kodu ve diskteki YEDİ badge varlığı (StreakBadgeT1…T7) üçü birden
    /// bu eşikleri gösteriyor. Kutlama merdiveni buradan okunur.
    static let milestones: [Int] = [7, 30, 90, 365, 730, 1280]

    /// Streak day count → tier. Fixed thresholds; days <= 0 hâlâ T7 göstersin
    /// (UI placeholder anlam taşır, "henüz başlanmadı" hissi için).
    static func forStreak(_ days: Int) -> StreakTier {
        switch days {
        case ..<7:        return .t7    // 0-6 days       — entry, ilk hafta
        case 7..<30:      return .t6    // 1 week+        — consistency
        case 30..<90:     return .t5    // 1 month+       — habit forming
        case 90..<365:    return .t4    // 1 quarter+     — discipline
        case 365..<730:   return .t3    // 1 year+        — committed
        case 730..<1280:  return .t2    // 2 years+       — veteran
        default:          return .t1    // 1280+ days     — legendary (~3.5 yıl)
        }
    }
}

/// Stand-alone streak tier badge view. Boyut parametrik; varsayılan 28pt
/// (Figma export size). Tier accent rengi opsiyonel halo overlay'inde
/// kullanılır — user wow factor için.
struct StreakBadgeView: View {
    let streak: Int
    var size: CGFloat = 28
    var showHalo: Bool = false

    private var tier: StreakTier { .forStreak(streak) }

    var body: some View {
        ZStack {
            if showHalo {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [tier.accentColor.opacity(0.45), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: size * 0.85
                        )
                    )
                    .frame(width: size * 1.6, height: size * 1.6)
            }
            Image(tier.assetName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: size, height: size)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        ForEach([0, 1, 2, 4, 8, 18, 50, 120], id: \.self) { days in
            HStack(spacing: 16) {
                StreakBadgeView(streak: days, size: 36, showHalo: true)
                Text("\(days) days → T\(StreakTier.forStreak(days).rawValue)")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.rdlMetin)
            }
        }
    }
    .padding()
    .background(Color.black)
}
