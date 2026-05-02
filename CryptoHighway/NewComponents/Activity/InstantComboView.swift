//
//  InstantComboView.swift
//  CryptoHighway
//
//  LFACore kartı — Activity sayfasına gömülü Laser Focus Again gameplay yüzeyi.
//  Renkler: deep navy zemin (odak derinliği), cyan→blue laser border, amber combo heat.
//

import SwiftUI

// MARK: - Palet (LFACore)

private enum LFACorePalette {
    static let bgDeepStart = Color(hex: "0A1128")      // derin navy (taban)
    static let bgDeepEnd   = Color(hex: "1A2345")      // hafif açık navy (üst)
    static let laserCyan   = Color(hex: "2DD4A8")      // brand — laser kaynağı
    static let laserBlue   = Color(hex: "60A5FA")      // derin maviye geçiş
    static let focusHeat   = Color(hex: "F59E0B")      // amber — combo heat (iç alev)
    static let flowPurple  = Color(hex: "8B5CF6")      // Omegatsu window pulse
    static let textBright  = Color(hex: "E5E7EB")      // phase text — soft white
    static let textMuted   = Color(hex: "94A3B8")      // idle muted
    static let textAccent  = Color(hex: "2DD4A8")      // "LFA" imzası
}

struct InstantComboView: View {
    @EnvironmentObject var lfaStore: LFAStore

    @State private var pumpScale: CGFloat = 1.0
    @State private var pumpWorkItem: DispatchWorkItem? = nil

    // Plan §29.2 — first-launch onboarding hint. Shows once, after 5 s of
    // idle, then disappears forever after the first tap.
    @AppStorage("lfaCoreFirstTapShown") private var firstTapShown: Bool = false
    @State private var showFirstTapHint: Bool = false
    @State private var firstTapHintWorkItem: DispatchWorkItem? = nil

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                Text(lfaStore.comboPhase == .idle ? "Instant Click." : "Laser Focus &")
                    .foregroundStyle(LFACorePalette.textBright)
                    .font(.inter(normalize(16), weight: .bold))
                    .animation(.none, value: lfaStore.comboPhase)

                comboContent
                    .scaleEffect(pumpScale, anchor: .leading)
                    .animation(.spring(response: 0.18, dampingFraction: 0.45), value: pumpScale)
            }

            Spacer()
        }
        .padding(.vertical, normalizeHeight(24))
        .padding(.horizontal, normalizeHeight(16))
        .overlay(alignment: .trailing) {
            LFAButton()
                .padding(.top, normalizeHeight(80))
                .padding(.trailing, normalizeHeight(20))
        }
        .background(cardBackground)
        .overlay(cardBorder)
        .shadow(
            color: chainGlowColor.opacity(chainGlowOpacity),
            radius: chainGlowRadius
        )
        .animation(.easeInOut(duration: 0.25), value: lfaStore.canUltimate)
        .animation(.easeInOut(duration: 0.25), value: lfaStore.canOmegatsu)
        // 2026-05-02 — Tap bug fix: `.onTapGesture` + `.gesture(DragGesture)`
        // birlikte uygulandığında SwiftUI gesture priority'sinde çakışma
        // oluyor; tap event swallow ediliyordu. Çözüm: DragGesture'ı
        // `.simultaneousGesture` ile geç → tap ve drag bağımsız recognize
        // edilir, sendNormal her tap'te fire eder. Ayrıca Ultimate/Omegatsu
        // window-aware fallback ile parent kart'a basıldığında da fire eder.
        .contentShape(Rectangle())
        .onTapGesture {
            dismissFirstTapHint()
            if lfaStore.canOmegatsu {
                lfaStore.sendOmegatsu()
                hapticFeedback(style: .heavy)
            } else if lfaStore.canUltimate {
                lfaStore.sendUltimate()
                hapticFeedback(style: .heavy)
            } else {
                lfaStore.sendNormal()
                hapticFeedback()
            }
            triggerPump()
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 30)
                .onEnded { _ in
                    dismissFirstTapHint()
                    lfaStore.sendDash()
                    hapticFeedback()
                    triggerPump()
                }
        )
        // onChange: LFAButton overlay içindeki Ultimate/Onegetsu button tap'lerini de yakalar.
        .onChange(of: lfaStore.slashTrigger) { _, _ in
            triggerPump()
        }
        .overlay(alignment: .bottomLeading) {
            firstTapHintOverlay
        }
        .onAppear {
            scheduleFirstTapHint()
        }
        .onDisappear {
            firstTapHintWorkItem?.cancel()
        }
    }

    // MARK: - First-tap onboarding hint (Plan §29.2)

    @ViewBuilder
    private var firstTapHintOverlay: some View {
        if showFirstTapHint && !firstTapShown {
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "hand.tap.fill")
                    .font(.system(size: normalize(11), weight: .semibold))
                    .foregroundStyle(LFACorePalette.laserCyan)
                Text("Tap to start your first combo")
                    .font(.inter(normalize(11), weight: .semibold))
                    .foregroundStyle(LFACorePalette.textBright)
            }
            .padding(.horizontal, normalizeWidth(10))
            .padding(.vertical, normalizeHeight(6))
            .background(
                Capsule()
                    .fill(LFACorePalette.bgDeepStart.opacity(0.85))
                    .overlay(
                        Capsule()
                            .strokeBorder(LFACorePalette.laserCyan.opacity(0.4), lineWidth: 0.5)
                    )
            )
            .padding(normalizeWidth(12))
            .transition(.opacity.combined(with: .move(edge: .bottom)))
            .allowsHitTesting(false)
        }
    }

    private func scheduleFirstTapHint() {
        guard !firstTapShown, lfaStore.comboPhase == .idle else { return }
        firstTapHintWorkItem?.cancel()
        let work = DispatchWorkItem {
            withAnimation(.easeIn(duration: 0.4)) {
                showFirstTapHint = true
            }
        }
        firstTapHintWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0, execute: work)
    }

    private func dismissFirstTapHint() {
        firstTapHintWorkItem?.cancel()
        if !firstTapShown {
            firstTapShown = true
        }
        if showFirstTapHint {
            withAnimation(.easeOut(duration: 0.25)) {
                showFirstTapHint = false
            }
        }
    }

    // MARK: - Card Background (deep navy gradient)

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: normalize(14))
            .fill(
                LinearGradient(
                    colors: [LFACorePalette.bgDeepStart, LFACorePalette.bgDeepEnd],
                    startPoint: .bottomLeading,
                    endPoint: .topTrailing
                )
            )
            .frame(maxHeight: normalizeHeight(104))
    }

    // MARK: - Card Border (laser gradient — chain window'da parlak)

    private var cardBorder: some View {
        RoundedRectangle(cornerRadius: normalize(14))
            .strokeBorder(
                LinearGradient(
                    colors: [
                        LFACorePalette.laserCyan.opacity(borderOpacity),
                        LFACorePalette.laserBlue.opacity(borderOpacity),
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                lineWidth: 1.2
            )
            .frame(maxHeight: normalizeHeight(104))
    }

    private var borderOpacity: Double {
        if lfaStore.canOmegatsu { return 0.9 }   // flow window
        if lfaStore.canUltimate { return 0.7 }   // reward window
        if lfaStore.comboPhase != .idle { return 0.5 } // active
        return 0.25                                    // idle
    }

    // MARK: - Chain glow (outer shadow, chain window'a göre renk + yoğunluk)

    private var chainGlowColor: Color {
        if lfaStore.canOmegatsu { return LFACorePalette.flowPurple }
        if lfaStore.canUltimate { return LFACorePalette.focusHeat }
        return LFACorePalette.laserCyan
    }

    private var chainGlowOpacity: Double {
        if lfaStore.canOmegatsu { return 0.45 }
        if lfaStore.canUltimate { return 0.35 }
        if lfaStore.comboPhase != .idle { return 0.18 }
        return 0.08
    }

    private var chainGlowRadius: CGFloat {
        if lfaStore.canOmegatsu { return 18 }
        if lfaStore.canUltimate { return 14 }
        return 10
    }

    // MARK: - Combo phase content

    @ViewBuilder
    private var comboContent: some View {
        switch lfaStore.comboPhase {
        case .idle:
            Text("tap to activate")
                .foregroundStyle(LFACorePalette.textMuted)
                .font(.inter(normalize(11), weight: .medium))

        case .firstTap:
            HStack(spacing: normalize(8)) {
                Text("Laser Focus! &")
                    .foregroundStyle(LFACorePalette.textBright)
                    .font(.inter(normalize(12), weight: .semibold))
                comboCounter
            }

        case .again:
            HStack(spacing: normalize(8)) {
                Text("AGAIN.")
                    .foregroundStyle(LFACorePalette.textBright)
                    .font(.inter(normalize(12), weight: .bold))
                comboCounter
            }
        }
    }

    // MARK: - Combo counter "13X LFA"

    /// Plan §49 — Threshold-based tier color sync with LFAPlayView §48.
    /// 0..<10 amber (focusHeat baseline) / 10..<100 amber + subtle cyan glow /
    /// 100..<1000 amber + amber glow / 1000+ red + red glow. iPhone Air 120fps:
    /// shadow GPU compositor pass, body re-eval ternary <0.01ms.
    private var comboCounter: some View {
        let comboValue = Int(lfaStore.rawCombo) ?? 0
        let (counterColor, glowColor, glowRadius) = comboTierStyle(comboValue)

        return HStack(alignment: .bottom, spacing: normalize(3)) {
            Text("\(lfaStore.displayCombo)X")
                .font(.inter(normalize(13), weight: .black))
                .foregroundStyle(counterColor)
                .shadow(color: glowColor, radius: glowRadius)
                .animation(.easeInOut(duration: 0.4), value: glowRadius)
            Text("LFA")
                .font(.inter(normalize(8), weight: .bold))
                .foregroundStyle(LFACorePalette.textAccent.opacity(0.85))  // cyan imza
                .padding(.bottom, 1)
        }
    }

    /// Plan §49 — Threshold-based combo tier styling. LFAPlayView §48
    /// helper'ıyla tutarlı (kompakt scale: glow radius 0/3/5/7 vs 72pt
    /// LFAPlayView'da 0/6/10/14). Brand alignment: tier color sequence
    /// amber→amber+cyan-glow→amber+amber-glow→red (drop tier rarity).
    private func comboTierStyle(_ value: Int) -> (Color, Color, CGFloat) {
        switch value {
        case 0..<10:
            return (LFACorePalette.focusHeat, .clear, 0)
        case 10..<100:
            return (LFACorePalette.focusHeat, LFACorePalette.laserCyan.opacity(0.4), 3)
        case 100..<1000:
            return (LFACorePalette.focusHeat, LFACorePalette.focusHeat.opacity(0.55), 5)
        default: // 1000+
            return (Color(hex: "EF4444"), Color(hex: "EF4444").opacity(0.65), 7)
        }
    }

    // MARK: - Pump animation

    private func triggerPump() {
        // Rapid fire: zaten 1.18 ise redundant @State willSet tetiklenmesin.
        // Reset closure'ı her zaman yenile ki peak süresi uzasın.
        if pumpScale != 1.18 { pumpScale = 1.18 }
        pumpWorkItem?.cancel()
        let workItem = DispatchWorkItem {
            pumpScale = 1.0
        }
        pumpWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.13, execute: workItem)
    }
}

#Preview {
    ZStack {
        Color.colorBackgroundDark.ignoresSafeArea()
        InstantComboView()
            .environmentObject(LFAStore())
            .environmentObject(LFAViewModel())
            .environmentObject(UserViewModel())
            .padding()
    }
}
