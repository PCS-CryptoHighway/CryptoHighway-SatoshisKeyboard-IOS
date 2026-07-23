//
//  LFADamageBurst.swift
//  CryptoHighway
//
//  Diablo 3-style Floating Combat Text (FCT) for LFA Core combo gains.
//
//  Design (D3 deep research):
//    - Each tap spawns an EPHEMERAL floating number = the combo delta
//    - Spawn pop: scale 0 → 1.0 with overshoot spring (~180ms)
//    - Float up: yOffset 0 → -110px easeOut over 900ms
//    - Fade out: opacity 1 → 0 in last 30% of lifetime
//    - Lifetime ~950ms total
//    - Pixel-perfect 4-direction black outline (NO blur, NO drop shadow flicker)
//    - Color tiers by delta magnitude (D3 critical color rules)
//    - Crit (1M+) = larger font + bright gold
//    - Random x-offset spread (-25..25) so rapid taps fan out
//

import SwiftUI

struct DamageBurst: Identifiable, Equatable {
    let id = UUID()
    let amount: Int
    let xOffset: CGFloat
    let isCrit: Bool

    static func make(amount: Int) -> DamageBurst {
        DamageBurst(
            amount: amount,
            // 2026-05-07 — DI Rift micro-tweak: xOffset variance -25→-45.
            // Rakamlar tek noktadan değil, "auradan" çıkar (rapid tap fan-out).
            // Activity LFACore card 80pt ortasında, ±45 sınır içi (taşma yok).
            xOffset: .random(in: -45...45),
            // Crit threshold 1M → 100K. Casual oyuncu daha sık crit görür
            // (dopamin), 1M+ ekstra "legendary" rengiyle (color tier ladder)
            // ayrıca öne çıkar.
            isCrit: amount >= 100_000
        )
    }
}

// MARK: - Emitter (tek kaynak — 2026-07-19 dalga 3 eliminasyonu)

/// Spawn + FIFO pool + auto-cleanup TEK reçete. İki kopya (InstantComboView
/// pool 10 / 1.1s, LFAPlayView pool 8 / 0.95s) çoktan ayrışmıştı — drift
/// görsel tutarsızlık üretir. DamageBurstView animasyonu 1.0s'de biter →
/// cleanup 1.05s. Tap zone'lara ve spawn tetikleyicilere sıfır dokunuş.
///
/// BİLİNÇLİ davranış değişimi (denetim kaydı): LFAPlayView pool 8→10 ve
/// lifetime 0.95→1.05 — eski 0.95s cleanup fade'in son 50ms'ini kesiyordu
/// (mid-fade pop). Unifikasyon hem drift'i hem o kesmeyi kapatır.
@MainActor
enum DamageBurstEmitter {
    static let poolLimit = 10
    static let lifetime: TimeInterval = 1.05

    static func spawn(amount: Int, into bursts: Binding<[DamageBurst]>) {
        let burst = DamageBurst.make(amount: amount)
        bursts.wrappedValue.append(burst)
        if bursts.wrappedValue.count > poolLimit {
            bursts.wrappedValue.removeFirst()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + lifetime) {
            bursts.wrappedValue.removeAll { $0.id == burst.id }
        }
    }
}

struct DamageBurstView: View {
    let burst: DamageBurst

    @State private var scale: CGFloat = 0
    @State private var opacity: Double = 1
    @State private var yOffset: CGFloat = 0

    var body: some View {
        Text("+\(formatBurst(burst.amount))")
            .font(.system(
                size: burst.isCrit ? 36 : 22,
                weight: .black,
                design: .monospaced
            ))
            .foregroundStyle(tierColor(burst.amount))
            // Pixel-perfect 4-direction black outline — radius=0, NO blur, NO ghost frame
            .shadow(color: .black, radius: 0, x: 1, y: 0)
            .shadow(color: .black, radius: 0, x: -1, y: 0)
            .shadow(color: .black, radius: 0, x: 0, y: 1)
            .shadow(color: .black, radius: 0, x: 0, y: -1)
            .scaleEffect(scale)
            .opacity(opacity)
            .offset(x: burst.xOffset, y: yOffset)
            .onAppear {
                // 2026-05-07 — DI Rift micro-tweak: crit'te "pop+settle".
                // Normal: spring 0→1.0 (D3 davranışı korundu).
                // Crit: bouncy spring 0→1.15 sonra easeOut ile 1.0'a oturur
                // (DI'da crit numbers ekstra "savor" hissi verir).
                if burst.isCrit {
                    withAnimation(.spring(response: 0.16, dampingFraction: 0.42)) {
                        scale = 1.15
                    }
                    withAnimation(.easeOut(duration: 0.18).delay(0.18)) {
                        scale = 1.0
                    }
                } else {
                    withAnimation(.spring(response: 0.18, dampingFraction: 0.5)) {
                        scale = 1.0
                    }
                }
                // Float up + fade — lifetime 950ms → 1100ms (daha leisurely
                // drift, daha "savor"). Fade timing korundu (last 30%).
                withAnimation(.easeOut(duration: 1.0)) {
                    yOffset = -130
                }
                withAnimation(.easeIn(duration: 0.27).delay(0.73)) {
                    opacity = 0
                }
            }
    }

    /// D3 tier color by delta magnitude — no-repeat continuous warmth ramp.
    /// 2026-05-05: User "1M+ gold güzel görünmüyor" — gold sadece 100-999'da
    /// kalır, 1M+ tier'ları magenta → violet → deep purple → pure white şeklinde
    /// ilerler. Crescendo etkisi: küçük taps cool/sade, büyük hits sıcak ve nadir.
    private func tierColor(_ amount: Int) -> Color {
        switch amount {
        case ..<100:                       return .white                            // normal
        case 100..<1_000:                  return Color.brandCyan             // cyan (warming)
        case 1_000..<10_000:               return Color(hex: "FBBF24")             // amber (focus heat)
        case 10_000..<100_000:             return Color.tierAncient             // orange (fury)
        case 100_000..<1_000_000:          return Color.brandRed             // red (massive)
        case 1_000_000..<10_000_000:       return Color(hex: "EC4899")             // hot pink (legendary)
        case 10_000_000..<100_000_000:     return Color(hex: "A78BFA")             // violet (mythic)
        case 100_000_000..<1_000_000_000:  return Color(hex: "7C3AED")             // deep purple (godlike)
        default:                            return .white                           // transcendent
        }
    }

    /// Burst sayı formatı — pixel-art kısaltma (B/M/K).
    /// FIX (audit MEDIUM): "$" suffix kaldırıldı — sim/no-real-money oyunda combo hasar
    /// sayısına para sembolü eklemek compliance çağrışımı yaratıyordu. Sayı değeri değişmedi.
    private func formatBurst(_ value: Int) -> String {
        let body: String
        if value >= 1_000_000_000      { body = String(format: "%.1fB", Double(value) / 1e9) }
        else if value >= 1_000_000     { body = String(format: "%.1fM", Double(value) / 1e6) }
        else if value >= 1_000         { body = String(format: "%.1fK", Double(value) / 1e3) }
        else                            { body = "\(value)" }
        return body
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        VStack(spacing: 60) {
            DamageBurstView(burst: DamageBurst.make(amount: 1))
            DamageBurstView(burst: DamageBurst.make(amount: 250))
            DamageBurstView(burst: DamageBurst.make(amount: 13_200))
            DamageBurstView(burst: DamageBurst.make(amount: 1_500_000))
        }
    }
}
