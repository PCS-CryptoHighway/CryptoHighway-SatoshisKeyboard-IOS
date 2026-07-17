//
//  ItemDropPopup.swift
//  CryptoHighway
//
//  Item drop popup — minimalist refined (Apple/Stripe/Linear language).
//  Tek tasarım dili tüm tier'lar için; rarity = tier rengi + glow yoğunluğu.
//  Loud "PRIMAL ANCIENT!" reklam dili kaldırıldı; haptic spam yok.
//
//  Tier-by-tier gradation:
//   • Basic   → toast-pill (top), SFX dismiss, light haptic
//   • Normal  → compact card, success haptic + chime
//   • Paragon → compact card + subtle particle (12), notification.success
//   • Ancient → compact card + warm glow + medium particle (20), rare chime
//   • Primal  → compact card + intense glow + particle (30), rare chime + 3 stage haptic
//

import SwiftUI

struct ItemDropPopup: View {
    let dropType: DropType
    let itemName: String
    /// Düşen item'ın kodu — yerel pixel-art ikon (ItemIcon). nil → jenerik simge.
    var itemCode: String? = nil
    let tier: ItemTier
    let onDismiss: () -> Void

    @State private var showContent = false
    @State private var showParticles = false
    @State private var overlayOpacity: Double = 0
    @State private var itemScale: CGFloat = 0.92
    @State private var textOpacity: Double = 0
    @State private var glowOpacity: Double = 0

    // Frame-mogging entry choreography (refined card only). One-shot,
    // layered on the existing scale + glow + text reveal.
    @State private var strokeTrim: CGFloat = 0
    @State private var topStripScaleX: CGFloat = 0
    @State private var cornerGemOpacity: Double = 0

    // 2026-06-11 — Tap-to-dismiss guard. Auto-dismiss asyncAfter + manuel
    // tap iki path; ikisi de dismissNow()'ı çağırınca state ikinci kez
    // mutate edilirse jitter + double onDismiss fire olur. Tek seferlik.
    @State private var didDismiss: Bool = false

    var body: some View {
        ZStack {
            // 2026-06-11 — Backdrop tap-to-dismiss (Blade & Soul). Önceki
            // "pass-through" kararı revize: drop popup'a tap → animation
            // cancel + dismiss. Tıklanmazsa kendi tier-based auto-dismiss
            // süresince kalır (2.2-5.5s). Basic toast backdrop kullanmaz.
            if dropType != .basic {
                Color.black.opacity(overlayOpacity)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture { dismissNow() }
            }

            switch dropType {
            case .basic:
                basicToast
                    .contentShape(Rectangle())
                    .onTapGesture { dismissNow() }
            case .normal:
                refinedCard(
                    accent: Color.brandMuted,
                    label: "NORMAL",
                    glowStrength: 0,
                    particleCount: 0
                )
                .contentShape(Rectangle())
                .onTapGesture { dismissNow() }
            case .paragon:
                // 2026-05-10 RDL — glow 0.18 → 0.14, particle 12 → 6.
                // Audit faz 1.5: GPU bütçe + Maximinimalist sade.
                refinedCard(
                    accent: Color(hex: "FBBF24"),
                    label: "PARAGON",
                    glowStrength: 0.14,
                    particleCount: 6
                )
                .contentShape(Rectangle())
                .onTapGesture { dismissNow() }
            case .ancient:
                // 2026-05-10 RDL — glow 0.28 → 0.20, particle 20 → 8.
                refinedCard(
                    accent: Color.tierAncient,
                    label: "ANCIENT",
                    glowStrength: 0.20,
                    particleCount: 8
                )
                .contentShape(Rectangle())
                .onTapGesture { dismissNow() }
            case .primalAncient:
                // 2026-05-10 RDL — glow 0.42 → 0.30, particle 30 → 12.
                // Note: ForgeParticles `min(N, 8)` clamp ediyor (line 155),
                // ama nominal değer audit önerisiyle uyumlu olsun.
                refinedCard(
                    accent: Color.brandRed,
                    label: "PRIMAL",
                    glowStrength: 0.30,
                    particleCount: 12,
                    isPrimal: true
                )
                .contentShape(Rectangle())
                .onTapGesture { dismissNow() }
            }
        }
        .onAppear {
            AmbienceManager.shared.duck(to: 0.08, restoreAfter: 2.5)
            startAnimation()
        }
    }

    // MARK: - Basic toast

    private var basicToast: some View {
        VStack {
            if showContent {
                HStack(spacing: normalizeWidth(8)) {
                    if let itemCode, ItemIcon.localAsset(for: itemCode) != nil {
                        ItemIcon(itemCode: itemCode, imageUrl: nil, size: normalize(18))
                    } else {
                        Image(systemName: "gift")
                            .font(.system(size: normalize(13), weight: .regular))
                            .foregroundStyle(Color(hex: "FBBF24"))
                    }
                    Text(itemName)
                        .font(.inter(normalize(12), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                    Text("earned")
                        .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                        .foregroundStyle(.colorTextDark.opacity(0.5))
                }
                .padding(.horizontal, normalizeWidth(14))
                .padding(.vertical, normalizeHeight(8))
                .background(
                    Capsule(style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(Capsule().fill(Color.deepNavy.opacity(0.55)))
                        .overlay(
                            Capsule()
                                .strokeBorder(Color(hex: "FBBF24").opacity(0.2), lineWidth: 0.5)
                        )
                        .shadow(color: .black.opacity(0.3), radius: 8, y: 2)
                )
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            Spacer()
        }
        .padding(.top, normalizeHeight(60))
    }

    // MARK: - Refined card (Normal / Paragon / Ancient / Primal)

    @ViewBuilder
    private func refinedCard(
        accent: Color,
        label: String,
        glowStrength: Double,
        particleCount: Int,
        isPrimal: Bool = false
    ) -> some View {
        ZStack {
            // 2026-05-02 — Performance fix (iPhone Air 120fps bütçesi).
            // Eski 440×440 glow circle ekran genişliğini (~393pt) aşıyordu →
            // popup ekran boyu uzayor + GPU pulse compositor pass'i çok
            // pahalıydı. 200×200'e küçültüldü; minimal aesthetic + compact.
            if glowStrength > 0 {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accent.opacity(glowStrength * glowOpacity), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: normalize(100)
                        )
                    )
                    .frame(width: normalize(200), height: normalize(200))
                    .allowsHitTesting(false)
            }

            // Particle burst — sadece showParticles=true iken. Count azaltıldı:
            // Primal 30→8, Ancient 20→5, Paragon 12→3. Particle ForEach + her
            // tick @State mutate main thread bütçesinde sıkışıklık yaratıyordu.
            if showParticles && particleCount > 0 {
                ForgeParticles(color: accent, count: min(particleCount, 8))
                    .allowsHitTesting(false)
            }

            VStack(spacing: normalizeHeight(18)) {
                // Frame-mog top hairline — center-out scan-sweep.
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [accent.opacity(0.0), accent, accent.opacity(0.0)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 1.5)
                    .frame(maxWidth: normalizeWidth(120))
                    .scaleEffect(x: topStripScaleX, y: 1, anchor: .center)

                // Tier label hairline indicator (üst, küçük, refined)
                HStack(spacing: normalizeWidth(6)) {
                    Circle()
                        .fill(accent)
                        .frame(width: normalize(5), height: normalize(5))
                    Text(label)
                        .font(.inter(normalize(10), weight: .black))
                        .foregroundStyle(accent)
                        .tracking(2.5)
                }
                .opacity(textOpacity)

                // Item visual frame
                TierFrameView(tier: tier, size: isPrimal ? .hero : .large) {
                    if let itemCode, ItemIcon.localAsset(for: itemCode) != nil {
                        // Düşen item'ın KENDİSİ kutlamanın yıldızı olsun.
                        ItemIcon(itemCode: itemCode, imageUrl: nil, contentMode: .fit)
                            .padding(normalize(6))
                    } else {
                        Image(systemName: isPrimal ? "flame.fill" : "sparkle")
                            .font(.system(size: normalize(isPrimal ? 36 : 26), weight: .regular))
                            .foregroundStyle(accent)
                    }
                }
                .scaleEffect(itemScale)

                // Item name — single line, bold but not screaming
                if textOpacity > 0 {
                    Text(itemName)
                        .font(.inter(normalize(15), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .opacity(textOpacity)
                        .padding(.horizontal, normalizeWidth(28))
                }
            }
            .padding(.vertical, normalizeHeight(28))
            .padding(.horizontal, normalizeWidth(36))
            .background(
                RoundedRectangle(cornerRadius: normalize(20))
                    .fill(Color.deepNavy)
                    .overlay(
                        // Frame-mog: tier-color vertical gradient stroke,
                        // saat yönünde çizilir. Eski düz hairline opacity
                        // 0.18 yerine gradient kendi falloff'unu yapar.
                        RoundedRectangle(cornerRadius: normalize(20))
                            .trim(from: 0, to: strokeTrim)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        accent.opacity(0.55),
                                        accent.opacity(0.10)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 0.7
                            )
                    )
                    .overlay(
                        // Corner gem signature — Paragon/Ancient/Primal'da
                        // görünür (gemTargetOpacity > 0). Normal sade kalır.
                        cornerGems(accent: accent)
                    )
                    // Shadow blur radius 30→12 ve 12→4 — eski values
                    // off-screen GPU compositor pass yüksekti, 120fps bütçe
                    // riski. Tek aksiyon shadow + minimal blur.
                    .shadow(color: accent.opacity(0.20), radius: 12, y: 4)
            )
            .frame(maxWidth: normalizeWidth(260))
        }
    }

    /// 4 corner diamond gems — fade in last as a ceremonial stamp.
    /// Static after appear; opacity controlled by `cornerGemOpacity`
    /// which animateRefined sets per-tier (Normal: 0, Paragon: 0.85,
    /// Ancient: 0.90, Primal: 0.95).
    private func cornerGems(accent: Color) -> some View {
        let gem: CGFloat = normalize(5)
        let inset: CGFloat = normalize(7)
        return VStack {
            HStack {
                FrameMogCornerGem(color: accent, size: gem)
                Spacer()
                FrameMogCornerGem(color: accent, size: gem)
            }
            Spacer()
            HStack {
                FrameMogCornerGem(color: accent, size: gem)
                Spacer()
                FrameMogCornerGem(color: accent, size: gem)
            }
        }
        .padding(inset)
        .opacity(cornerGemOpacity)
        .allowsHitTesting(false)
    }

    // MARK: - Animation orchestrator

    private func startAnimation() {
        switch dropType {
        case .basic:
            // Toast pop, short stay, slide out
            SFXManager.shared.play(.combo, haptic: .selectionChange)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.78)) {
                showContent = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                withAnimation(.easeOut(duration: 0.25)) { showContent = false }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { onDismiss() }
            }

        case .normal:
            SFXManager.shared.play(.success, haptic: .successPop)
            animateRefined(overlay: 0.45, autoDismiss: 2.8, gemTargetOpacity: 0)

        case .paragon:
            SFXManager.shared.play(.success, haptic: .successPop)
            animateRefined(overlay: 0.55, autoDismiss: 3.4, gemTargetOpacity: 0.85)

        case .ancient:
            SFXManager.shared.play(.rare, haptic: .heavy)
            animateRefined(overlay: 0.68, autoDismiss: 4.0, gemTargetOpacity: 0.90)
            // Single heavy follow-up after reveal — no spam
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                SFXManager.shared.haptic(.successPop)
            }

        case .primalAncient:
            SFXManager.shared.play(.rare, haptic: .heavy)
            animateRefined(overlay: 0.78, autoDismiss: 5.5, gemTargetOpacity: 0.95)
            // 3-stage refined haptic ladder (no 15x spam)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                SFXManager.shared.haptic(.heavy)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                SFXManager.shared.haptic(.successPop)
            }
        }
    }

    /// Common timing for non-basic tiers — backdrop fade, item bring-in,
    /// glow pulse, text reveal, plus frame-mog stages (top hairline scan,
    /// stroke draw-in, corner gem signature). One-shot, no repeatForever.
    private func animateRefined(
        overlay: Double,
        autoDismiss: TimeInterval,
        gemTargetOpacity: Double
    ) {
        // Reset frame-mog state (in case popup re-shows mid-session)
        strokeTrim = 0
        topStripScaleX = 0
        cornerGemOpacity = 0

        withAnimation(.easeIn(duration: 0.28)) {
            overlayOpacity = overlay
        }
        // T+0.05: top hairline scan-sweep
        withAnimation(.easeOut(duration: 0.45).delay(0.05)) {
            topStripScaleX = 1
        }
        // T+0.10: outer stroke draws clockwise
        withAnimation(.easeOut(duration: 0.85).delay(0.10)) {
            strokeTrim = 1
        }
        withAnimation(.spring(response: 0.55, dampingFraction: 0.72).delay(0.18)) {
            itemScale = 1.0
            showParticles = true
        }
        withAnimation(.easeOut(duration: 0.6).delay(0.20)) {
            glowOpacity = 1.0
        }
        withAnimation(.easeOut(duration: 0.35).delay(0.55)) {
            textOpacity = 1.0
        }
        // T+1.10: corner gems land last (Paragon+ only)
        if gemTargetOpacity > 0 {
            withAnimation(.easeOut(duration: 0.35).delay(1.10)) {
                cornerGemOpacity = gemTargetOpacity
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + autoDismiss) {
            dismissNow()
        }
    }

    private func dismissNow() {
        guard !didDismiss else { return }
        didDismiss = true
        SFXManager.shared.haptic(.light)
        withAnimation(.easeOut(duration: 0.25)) {
            overlayOpacity = 0
            itemScale = 0.96
            textOpacity = 0
            glowOpacity = 0
            showContent = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            onDismiss()
        }
    }
}

// MARK: - Drop Type

enum DropType {
    case basic
    case normal
    case paragon
    case ancient
    case primalAncient

    static func from(tier: ItemTier) -> DropType {
        switch tier {
        case .standard: return .normal
        case .paragon: return .paragon
        case .ancient: return .ancient
        case .primalAncient: return .primalAncient
        }
    }
}
