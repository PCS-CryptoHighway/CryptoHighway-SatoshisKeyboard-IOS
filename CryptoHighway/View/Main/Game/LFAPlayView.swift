//
//  LFAPlayView.swift
//  CryptoHighway
//

import SwiftUI

struct LFAPlayView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var userVM: UserViewModel
    /// Streak günü — Ultimate locked toast'unda combo×streak multiplier hesabı için.
    @EnvironmentObject var signalVM: SignalViewModel

    @StateObject private var tycoonVM = TycoonViewModel()

    @State private var pumpScale: CGFloat = 1.0
    @State private var pumpWorkItem: DispatchWorkItem? = nil
    @State private var showTutorial = false
    @State private var showHarvestSheet = false
    // omegatsu result + item drop artık global — LFAOmegatsuResultHost MainTabView'da

    // Plan §29.2 — first-time only chain hints. Each shown for 2 s the
    // first time the corresponding window opens, then never again.
    @AppStorage("lfaUltimateHintShown") private var ultimateHintShown: Bool = false
    @AppStorage("lfaOmegatsuHintShown") private var omegatsuHintShown: Bool = false
    @State private var showUltimateHint: Bool = false
    @State private var showOmegatsuHint: Bool = false

    // Plan §55 — Window-gated pulse animasyonu LFAButton (Activity LFACore
    // §46) ile aynı dil. Idle'da @State mutate olmaz → body re-eval YOK,
    // iPhone Air 120fps korumalı. canUltimate / canOmegatsu open olunca
    // pulse start, close olunca scale 1.0 ease-out.
    @State private var ultimatePulse: CGFloat = 1.0
    @State private var omegatsuPulse: CGFloat = 1.0

    private let haptic = UIImpactFeedbackGenerator(style: .medium)
    private let heavyHaptic = UIImpactFeedbackGenerator(style: .heavy)

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            // 2026-05-02 — LFALaserView görsel diliyle hizalandı: starfield
            // backdrop sci-fi tutarlılık için. Gameplay etkilenmez (statik
            // dekoratif arka plan, allowsHitTesting false ile multi-touch'a
            // engel olmaz).
            VStack(spacing: 0) {
                Spacer().frame(height: normalizeHeight(60))
                StarfieldBackdrop(
                    starCount: 60,
                    height: normalizeHeight(420),
                    accent: Color(hex: "2DD4A8")
                )
                .allowsHitTesting(false)
                Spacer()
            }
            .ignoresSafeArea(edges: .horizontal)

            VStack(spacing: 0) {
                // Top-Navigator (multi-touch HARIÇ — header tıklamaları kendi davranışı)
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                // Top-Navigator ile main-navigator arasındaki TÜM alan tap/dash atılabilir.
                // Multi-touch (max 4) arka plana yerleşir; sub-header butonları (leaf/info/gear),
                // gameArea Spacer'ları, action buttons (Ultimate/Normal/Right) Z-order önde
                // olduğundan kendi tap'lerini yakalar; aralarındaki boş bölgeler arka plana düşer.
                ZStack {
                    MultiTouchTapView(
                        maxTouches: 4,
                        swipeThresholdPt: 30,
                        onTap: {
                            lfaStore.sendNormal()
                            haptic.impactOccurred()
                            triggerPump()
                        },
                        onSwipe: {
                            lfaStore.sendDash()
                            heavyHaptic.impactOccurred()
                            triggerPump()
                        }
                    )

                    VStack(spacing: 0) {
                        // LFA sub-header — refined hairline brand mark + 3 tooled icon buttons
                        HStack(spacing: normalizeWidth(10)) {
                            // Brand mark: refined dot + monospaced caps (TopNavigatorBar dili)
                            HStack(spacing: normalizeWidth(6)) {
                                Circle()
                                    .fill(Color(hex: "2DD4A8"))
                                    .frame(width: normalize(5), height: normalize(5))
                                Text("LASER FOCUS AGAIN")
                                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                                    .foregroundStyle(.colorTextDark)
                                    .tracking(2)
                            }
                            .allowsHitTesting(false)

                            Spacer()

                            HStack(spacing: normalizeWidth(8)) {
                                subHeaderIcon(systemName: "leaf", accent: Color(hex: "2DD4A8")) {
                                    SFXManager.shared.haptic(.light)
                                    showHarvestSheet = true
                                }
                                subHeaderIcon(systemName: "info.circle") {
                                    SFXManager.shared.haptic(.light)
                                    showTutorial = true
                                }
                                subHeaderIcon(systemName: "gearshape") {
                                    SFXManager.shared.haptic(.light)
                                    router.pushLFACoreSettings()
                                }
                            }
                        }
                        .padding(.horizontal, normalizeWidth(14))
                        .padding(.vertical, normalizeHeight(10))

                        // Game area — comboDisplay merkezde, etrafındaki Spacer'lar tap'i geçirir
                        gameArea
                            .allowsHitTesting(false) // text/score tap'i bloklamasın

                        // Action buttons — kendi tap'lerini yakalarlar (Z-order'da MultiTouch'ın önünde)
                        actionButtons
                            .padding(.bottom, normalizeHeight(40))
                    }
                }
            }

            // Slash FX overlay
            LFASlashOverlay()
                .allowsHitTesting(false)

            // Omegatsu result overlay + ItemDropPopup global — LFAOmegatsuResultHost MainTabView'da
        }
        // Custom HeaderView üstte kendi chrome'unu çiziyor — system nav bar gizlenir.
        // Bu olmazsa push'lanan LFAPlayView'ın üstünde NavigationStack'in default back chevron'u
        // + transparent toolbar kalıyor ve StreakHubView'a dönünce "black screen with chevron"
        // buglı görüntüsü ortaya çıkıyor.
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showTutorial) {
            LFATutorialView()
        }
        .sheet(isPresented: $showHarvestSheet) {
            PassiveHarvestSheet(tycoonVM: tycoonVM)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationBackground(Color.colorTabBar)
        }
        .onAppear {
            haptic.prepare()
            heavyHaptic.prepare()
            // resetGame() KALDIRILDI — LFA 7/24 aktif, combo sunucuda kalıcı.
            // Sayfa açıldığında combo sıfırlanmamalı.

            if lfaStore.items.isEmpty {
                lfaVM.getLfaItems {
                    lfaStore.setItems(lfaVM.items)
                }
            }
            // Plan §59 — Page title sol-üst Top-Navigator'un yukarısında.
            router.pageTitle = "LFA Play"
        }
        // Plan §29.2 — surface the chain windows with a one-time label
        // the very first time each opens. Disappears after 2 s and never
        // returns once flagged.
        .onChange(of: lfaStore.canUltimate) { _, can in
            // Plan §55 + §58 PASS 2 — Pulse magnitude 1.10 → 1.06, duration
            // 1.4 → 1.8s. Premium breathing, daha subtle. 120fps korumalı.
            if can {
                withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                    ultimatePulse = 1.06
                }
            } else {
                withAnimation(.easeOut(duration: 0.18)) {
                    ultimatePulse = 1.0
                }
            }
            // Plan §29.2 first-time hint
            guard can, !ultimateHintShown else { return }
            withAnimation(.easeIn(duration: 0.2)) { showUltimateHint = true }
            ultimateHintShown = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeOut(duration: 0.25)) { showUltimateHint = false }
            }
        }
        .onChange(of: lfaStore.canOmegatsu) { _, can in
            // Plan §55 + §58 PASS 2 — 1.12 → 1.08, 1.6 → 2.0s premium breathing.
            if can {
                withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                    omegatsuPulse = 1.08
                }
            } else {
                withAnimation(.easeOut(duration: 0.18)) {
                    omegatsuPulse = 1.0
                }
            }
            // Plan §29.2 first-time hint
            guard can, !omegatsuHintShown else { return }
            withAnimation(.easeIn(duration: 0.2)) { showOmegatsuHint = true }
            omegatsuHintShown = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeOut(duration: 0.25)) { showOmegatsuHint = false }
            }
        }
        // Ultimate consumed → consumed_combo backend'de lock'lanır.
        // Toast yerine dedicated DropMultiplierLockedOverlayHost (MainTabView'da global mount).
        // Banner: stacked multiplier + Primal/Ancient/Paragon tier preview rates.
        // (lastP1xEarned consumption host tarafında yapılır — burada onChange artık yok.)
        // omegatsu result listener global (LFAOmegatsuResultHost MainTabView'da)
    }

    // MARK: - Game Area

    private var gameArea: some View {
        VStack {
            Spacer()

            comboDisplay
                .scaleEffect(pumpScale)
                .animation(.spring(response: 0.18, dampingFraction: 0.45), value: pumpScale)

            Spacer()

            if lfaStore.rawScore != "0" {
                // 2026-05-02 — LFALaser monospaced HUD: SCORE label + digit
                // tween. bgEnd capsule ile readout chip görünümü.
                HStack(spacing: normalizeWidth(8)) {
                    Text("SCORE")
                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                        .foregroundStyle(Color(hex: "94A3B8"))
                        .tracking(2)
                    Text(lfaStore.displayScore)
                        .font(.system(size: normalize(14), weight: .black, design: .monospaced))
                        .foregroundStyle(Color(hex: "2DD4A8"))
                        .contentTransition(.numericText())
                }
                .padding(.horizontal, normalizeWidth(14))
                .padding(.vertical, normalizeHeight(8))
                .background(
                    Capsule()
                        .fill(Color(hex: "1A2345").opacity(0.5))
                        .overlay(
                            Capsule()
                                .strokeBorder(Color(hex: "2DD4A8").opacity(0.18), lineWidth: 0.5)
                        )
                )
                .padding(.bottom, normalizeHeight(8))
            }
        }
    }

    // MARK: - Combo Display

    /// Plan §48 — Threshold-based color + glow scaling. Combo arttıkça text
    /// rengi cyan → amber → red (tier-aligned: laser → focus heat → primal),
    /// shadow radius linear scale (0 → 16). Body re-eval'de ternary ucuz;
    /// shadow GPU compositor pass, main thread maliyet 0. iPhone Air 120fps.
    private var comboDisplay: some View {
        let comboValue = Int(lfaStore.rawCombo) ?? 0
        let (textColor, glowColor, glowRadius) = comboTierStyle(comboValue)

        return VStack(spacing: normalizeHeight(8)) {
            // 2026-05-02 — LFALaserView monospaced HUD diliyle uyumlu.
            // Rounded → monospaced (digit tween + sci-fi readout).
            Text(lfaStore.displayCombo)
                .font(.system(size: normalize(72), weight: .black, design: .monospaced))
                .foregroundStyle(textColor)
                .contentTransition(.numericText())
                .shadow(color: glowColor, radius: glowRadius)
                .animation(.easeInOut(duration: 0.4), value: glowRadius)

            Text(lfaStore.rawCombo == "0" ? "◇  TAP TO START  ◇" : "◇  COMBO  ◇")
                .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                .foregroundStyle(Color(hex: "2DD4A8").opacity(0.65))
                .tracking(3)
        }
    }

    /// Threshold-based combo tier styling.
    /// - 0..<10:  default text + 0 glow (idle / low combo)
    /// - 10..<100: subtle cyan glow (heating up)
    /// - 100..<1000: amber text + amber glow (focus heat)
    /// - 1000+: red text + red glow (primal — visceral)
    private func comboTierStyle(_ value: Int) -> (Color, Color, CGFloat) {
        switch value {
        case 0..<10:
            return (.colorTextDark, .clear, 0)
        case 10..<100:
            return (.colorTextDark, Color(hex: "2DD4A8").opacity(0.4), 6)
        case 100..<1000:
            return (Color(hex: "FBBF24"), Color(hex: "F59E0B").opacity(0.55), 10)
        default: // 1000+
            return (Color(hex: "EF4444"), Color(hex: "EF4444").opacity(0.65), 14)
        }
    }

    // MARK: - Action Buttons
    // Layout: [Ultimate (left)] [Normal (center)] [Onegetsu/Omegatsu (right)]

    private var actionButtons: some View {
        HStack(spacing: normalizeWidth(16)) {
            ultimateButton
            normalButton
            rightButton
        }
        .padding(.horizontal, normalizeWidth(24))
    }

    // MARK: - Normal Button (center) — tap = Normal
    // Plan §47 — shadow radius 14→8 (idle GPU yükü minimize), LFAPressStyle
    // tactile cevap. Center button her zaman aktif olduğundan shadow kalır
    // ama daha hafif. iPhone Air 120fps korumalı.

    private var normalButton: some View {
        Button {
            lfaStore.sendNormal()
            SFXManager.shared.haptic(.medium)
            triggerPump()
        } label: {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "2DD4A8"), Color(hex: "10B981")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: normalizeWidth(72), height: normalizeWidth(72))
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white.opacity(0.18), lineWidth: 0.5)
                    )
                    .shadow(color: Color(hex: "2DD4A8").opacity(0.35), radius: 8, y: 1)

                Image("cryptohighway2")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(36), height: normalizeWidth(36))
                    .foregroundStyle(.colorBackgroundDark)
            }
        }
        .buttonStyle(LFAPressStyle())
    }

    // MARK: - Ultimate Button (left) — combo'yu burn, P1X yield
    // Refined: gradient fill when active, hairline border, decisive SFX on tap.

    private var ultimateButton: some View {
        Button {
            SFXManager.shared.play(.combo, haptic: .heavy)
            lfaStore.sendUltimate()
        } label: {
            ZStack {
                // Plan §55 — LFAButton (Activity LFACore §46) tasarım
                // dilinin LFAPlayView'a parite uygulaması. RippleEffect
                // (sustained main-thread pulse) kaldırıldı; yerine
                // window-gated radial glow halo + pulse animation. Aynı
                // refined Apple-grade visual hierarchy.

                // Conditional glow halo — yalnız canUltimate açıkken render.
                // Idle'da view tree'den çıkar (GPU compositor pass yok).
                if lfaStore.canUltimate {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(hex: "F59E0B").opacity(0.55),
                                    Color(hex: "F59E0B").opacity(0.18),
                                    .clear,
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: normalizeWidth(48),
                            )
                        )
                        .frame(width: normalizeWidth(96), height: normalizeWidth(96))
                        .scaleEffect(ultimatePulse)
                        .transition(.opacity)
                }

                // Conditional rendering: idle state'te shadow YOK,
                // active state gradient + shadow + scale pulse.
                if lfaStore.canUltimate {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "FBBF24"), Color(hex: "F59E0B")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: normalizeWidth(56), height: normalizeWidth(56))
                        .overlay(
                            Circle()
                                .strokeBorder(Color(hex: "F59E0B").opacity(0.5), lineWidth: 0.5)
                        )
                        .shadow(color: Color(hex: "F59E0B").opacity(0.45), radius: 10, y: 2)
                        .scaleEffect(ultimatePulse * 0.96)
                        .transition(.opacity)
                } else {
                    Circle()
                        .fill(Color(hex: "F59E0B").opacity(0.08))
                        .frame(width: normalizeWidth(56), height: normalizeWidth(56))
                        .overlay(
                            Circle()
                                .strokeBorder(Color(hex: "F59E0B").opacity(0.18), lineWidth: 0.5)
                        )
                }

                Image(systemName: "bolt.trianglebadge.exclamationmark.fill")
                    .font(.system(size: normalize(22), weight: .semibold))
                    .foregroundStyle(
                        lfaStore.canUltimate ? .colorBackgroundDark : Color(hex: "F59E0B").opacity(0.3)
                    )
            }
        }
        .buttonStyle(LFAPressStyle())
        .disabled(!lfaStore.canUltimate)
        .overlay(alignment: .top) {
            chainHintLabel(text: "Tap Ultimate!", color: Color(hex: "F59E0B"), visible: showUltimateHint)
        }
        .animation(.easeInOut(duration: 0.25), value: lfaStore.canUltimate)
    }

    // MARK: - Right Button — Onegetsu normally, Omegatsu after Ultimate
    // Refined: Omegatsu = boss spawn → success SFX (big moment); Onegetsu = combo SFX.

    private var rightButton: some View {
        Button {
            if lfaStore.canOmegatsu {
                SFXManager.shared.play(.success, haptic: .successPop)
                lfaStore.sendOmegatsu()
            } else {
                SFXManager.shared.play(.combo, haptic: .heavy)
                lfaStore.sendOnegetsu()
            }
        } label: {
            ZStack {
                // Plan §55 — LFAButton (Activity LFACore §46) tasarım dili
                // parite. RippleEffect + shakeRotation kaldırıldı; yerine
                // window-gated purple radial glow halo + pulse. Refined.

                // Conditional glow halo — yalnız canOmegatsu açıkken render.
                if lfaStore.canOmegatsu {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(hex: "8B5CF6").opacity(0.65),
                                    Color(hex: "8B5CF6").opacity(0.20),
                                    .clear,
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: normalizeWidth(50),
                            )
                        )
                        .frame(width: normalizeWidth(100), height: normalizeWidth(100))
                        .scaleEffect(omegatsuPulse)
                        .transition(.opacity)
                }

                if lfaStore.canOmegatsu {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "A78BFA"), Color(hex: "8B5CF6")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: normalizeWidth(56), height: normalizeWidth(56))
                        .overlay(
                            Circle()
                                .strokeBorder(Color(hex: "8B5CF6").opacity(0.5), lineWidth: 0.5)
                        )
                        .shadow(color: Color(hex: "8B5CF6").opacity(0.45), radius: 10, y: 2)
                        .scaleEffect(omegatsuPulse * 0.96)
                        .transition(.opacity)
                } else {
                    Circle()
                        .fill(Color(hex: "8B5CF6").opacity(0.08))
                        .frame(width: normalizeWidth(56), height: normalizeWidth(56))
                        .overlay(
                            Circle()
                                .strokeBorder(Color(hex: "8B5CF6").opacity(0.18), lineWidth: 0.5)
                        )
                }

                if lfaStore.canOmegatsu {
                    Image(systemName: "scope")
                        .font(.system(size: normalize(24), weight: .semibold))
                        .foregroundStyle(.colorBackgroundDark)
                } else {
                    Image("electric")
                        .opacity(lfaStore.rawCombo != "0" ? 1 : 0.4)
                }
            }
        }
        .buttonStyle(LFAPressStyle())
        .overlay(alignment: .top) {
            chainHintLabel(text: "Tap Omegatsu!", color: Color(hex: "8B5CF6"), visible: showOmegatsuHint)
        }
        .animation(.easeInOut(duration: 0.25), value: lfaStore.canOmegatsu)
    }

    // Plan §29.2 — first-time chain hint capsule label (Ultimate / Omegatsu).
    @ViewBuilder
    private func chainHintLabel(text: String, color: Color, visible: Bool) -> some View {
        if visible {
            Text(text)
                .font(.inter(normalize(10), weight: .black))
                .foregroundStyle(.colorBackgroundDark)
                .tracking(1.2)
                .padding(.horizontal, normalizeWidth(8))
                .padding(.vertical, normalizeHeight(4))
                .background(
                    Capsule()
                        .fill(color)
                        .shadow(color: color.opacity(0.5), radius: 6, y: 2)
                )
                .offset(y: -normalizeHeight(28))
                .transition(.opacity.combined(with: .move(edge: .bottom)))
                .allowsHitTesting(false)
        }
    }

    // MARK: - Pump Animation

    /// Sub-header icon button — hairline circular bg, accent foreground.
    private func subHeaderIcon(
        systemName: String,
        accent: Color = Color(hex: "94A3B8"),
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: normalize(14), weight: .regular))
                .foregroundStyle(accent.opacity(0.85))
                .frame(width: normalize(30), height: normalize(30))
                .background(
                    Circle()
                        .fill(Color(hex: "0A1128").opacity(0.5))
                        .overlay(
                            Circle()
                                .strokeBorder(accent.opacity(0.18), lineWidth: 0.5)
                        )
                )
        }
        .buttonStyle(ScaleButtonStyle())
    }

    /// Backend lfa.waterfall.ts comboMultiplier ile birebir.
    /// combo > 1B → 1M cap; combo == 0 → 1; aksi halde combo × 0.0001 (min 1).
    private func computeLiveComboMul(_ combo: Double) -> Double {
        guard combo.isFinite, combo >= 0 else { return 1 }
        if combo > 1_000_000_000 { return 1_000_000 }
        if combo == 0 { return 1 }
        return max(1, combo * 0.0001)
    }

    /// Multiplier kısa format: ×1, ×42, ×1.2K, ×3.4M, ×1.2B.
    private func formatBigMul(_ value: Double) -> String {
        if value >= 1_000_000_000 { return String(format: "%.1fB", value / 1_000_000_000) }
        if value >= 1_000_000     { return String(format: "%.1fM", value / 1_000_000) }
        if value >= 1_000         { return String(format: "%.1fK", value / 1_000) }
        return "\(Int(value))"
    }

    private func triggerPump() {
        // Rapid fire: zaten 1.12 ise redundant @State willSet tetiklenmesin.
        // Reset closure'ı her zaman yenile ki peak süresi uzasın.
        if pumpScale != 1.12 { pumpScale = 1.12 }
        pumpWorkItem?.cancel()
        let workItem = DispatchWorkItem {
            pumpScale = 1.0
        }
        pumpWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.13, execute: workItem)
    }
}

#Preview {
    LFAPlayView()
        .environmentObject(LFAStore())
        .environmentObject(LFAViewModel())
        .environmentObject(UserViewModel())
}
