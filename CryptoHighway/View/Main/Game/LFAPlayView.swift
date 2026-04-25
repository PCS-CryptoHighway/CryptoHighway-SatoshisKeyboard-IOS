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

    private let haptic = UIImpactFeedbackGenerator(style: .medium)
    private let heavyHaptic = UIImpactFeedbackGenerator(style: .heavy)

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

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
        }
        // Plan §29.2 — surface the chain windows with a one-time label
        // the very first time each opens. Disappears after 2 s and never
        // returns once flagged.
        .onChange(of: lfaStore.canUltimate) { _, can in
            guard can, !ultimateHintShown else { return }
            withAnimation(.easeIn(duration: 0.2)) { showUltimateHint = true }
            ultimateHintShown = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeOut(duration: 0.25)) { showUltimateHint = false }
            }
        }
        .onChange(of: lfaStore.canOmegatsu) { _, can in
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
                Text("Score: \(lfaStore.displayScore)")
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(Color(hex: "2DD4A8").opacity(0.8))
                    .padding(.bottom, normalizeHeight(8))
            }
        }
    }

    // MARK: - Combo Display

    private var comboDisplay: some View {
        VStack(spacing: normalizeHeight(8)) {
            Text(lfaStore.displayCombo)
                .font(.system(size: normalize(72), weight: .black, design: .rounded))
                .foregroundStyle(.colorTextDark)
                .contentTransition(.numericText())
                // .animation spring kaldırıldı — contentTransition zaten digit tween yapıyor.
                // Rapid-fire'da her tap'te spring zinciri CPU yakıyordu.

            Text(lfaStore.rawCombo == "0" ? "TAP TO START" : "COMBO")
                .font(.dmSans(normalize(14), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(3)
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
    // Refined: gradient fill, subtle border, no SFX (too frequent), light haptic.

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
                    .shadow(color: Color(hex: "2DD4A8").opacity(0.45), radius: 14, y: 2)

                Image("cryptohighway2")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(36), height: normalizeWidth(36))
                    .foregroundStyle(.colorBackgroundDark)
            }
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Ultimate Button (left) — combo'yu burn, P1X yield
    // Refined: gradient fill when active, hairline border, decisive SFX on tap.

    private var ultimateButton: some View {
        Button {
            SFXManager.shared.play(.combo, haptic: .heavy)
            lfaStore.sendUltimate()
        } label: {
            ZStack {
                Circle()
                    .fill(
                        lfaStore.canUltimate
                            ? AnyShapeStyle(
                                LinearGradient(
                                    colors: [Color(hex: "FBBF24"), Color(hex: "F59E0B")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            : AnyShapeStyle(Color(hex: "F59E0B").opacity(0.08))
                    )
                    .frame(width: normalizeWidth(56), height: normalizeWidth(56))
                    .overlay(
                        Circle()
                            .strokeBorder(
                                Color(hex: "F59E0B").opacity(lfaStore.canUltimate ? 0.5 : 0.18),
                                lineWidth: 0.5
                            )
                    )
                    .shadow(
                        color: Color(hex: "F59E0B").opacity(lfaStore.canUltimate ? 0.45 : 0),
                        radius: 12, y: 2
                    )

                Image(systemName: "bolt.trianglebadge.exclamationmark.fill")
                    .font(.system(size: normalize(22), weight: .semibold))
                    .foregroundStyle(
                        lfaStore.canUltimate ? .colorBackgroundDark : Color(hex: "F59E0B").opacity(0.3)
                    )
            }
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(!lfaStore.canUltimate)
        .background {
            if lfaStore.canUltimate {
                RippleEffect(isActive: true)
            }
        }
        .overlay(alignment: .top) {
            chainHintLabel(text: "Tap Ultimate!", color: Color(hex: "F59E0B"), visible: showUltimateHint)
        }
        .animation(.easeInOut(duration: 0.3), value: lfaStore.canUltimate)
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
                Circle()
                    .fill(
                        lfaStore.canOmegatsu
                            ? AnyShapeStyle(
                                LinearGradient(
                                    colors: [Color(hex: "A78BFA"), Color(hex: "8B5CF6")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            : AnyShapeStyle(Color(hex: "8B5CF6").opacity(0.08))
                    )
                    .frame(width: normalizeWidth(56), height: normalizeWidth(56))
                    .overlay(
                        Circle()
                            .strokeBorder(
                                Color(hex: "8B5CF6").opacity(lfaStore.canOmegatsu ? 0.5 : 0.18),
                                lineWidth: 0.5
                            )
                    )
                    .shadow(
                        color: Color(hex: "8B5CF6").opacity(lfaStore.canOmegatsu ? 0.45 : 0),
                        radius: 12, y: 2
                    )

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
        .buttonStyle(ScaleButtonStyle())
        .background {
            if lfaStore.canOmegatsu {
                RippleEffect(isActive: true)
            }
        }
        .overlay(alignment: .top) {
            chainHintLabel(text: "Tap Omegatsu!", color: Color(hex: "8B5CF6"), visible: showOmegatsuHint)
        }
        .shakeRotation(isActive: lfaStore.canOmegatsu, intensity: 10)
        .animation(.easeInOut(duration: 0.3), value: lfaStore.canOmegatsu)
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
