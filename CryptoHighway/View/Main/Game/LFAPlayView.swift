//
//  LFAPlayView.swift
//  CryptoHighway
//

import SwiftUI

struct LFAPlayView: View {
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var userVM: UserViewModel

    @State private var pumpScale: CGFloat = 1.0
    @State private var showClaimSuccess = false
    @State private var claimedCombo: Int = 0

    private let haptic = UIImpactFeedbackGenerator(style: .medium)

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                Header(pageName: "\(lfaStore.gameMode.rawValue) Mode")

                Spacer()

                // Combo display
                comboDisplay
                    .scaleEffect(pumpScale)
                    .animation(.spring(response: 0.18, dampingFraction: 0.45), value: pumpScale)

                Spacer()

                // CPS indicator
                if lfaStore.cps > 0 {
                    Text("CPS: \(String(format: "%.1f", lfaStore.cps))")
                        .font(.dmSans(normalize(14), weight: .bold))
                        .foregroundStyle(Color(hex: "2DD4A8").opacity(0.8))
                        .padding(.bottom, normalizeHeight(8))
                }

                // Action buttons
                actionButtons
                    .padding(.bottom, normalizeHeight(40))
            }

            // Slash FX overlay
            LFASlashOverlay()

            // Claim success overlay
            if showClaimSuccess {
                claimSuccessOverlay
            }
        }
        .onAppear {
            haptic.prepare()
            lfaStore.resetGame()
            lfaStore.startTimer()

            // Fetch items if not already loaded
            if lfaStore.items.isEmpty {
                lfaVM.getLfaItems {
                    lfaStore.setItems(lfaVM.items)
                }
            }
        }
        .onDisappear {
            lfaStore.stopTimer()
            // Auto-claim on leave if combo > 0 and mode uses claim
            if lfaStore.gameMode.usesClaim && lfaStore.combo > 0 {
                claimCombo()
            }
        }
    }

    // MARK: - Combo Display

    private var comboDisplay: some View {
        VStack(spacing: normalizeHeight(8)) {
            // Mode icon
            Image(systemName: lfaStore.gameMode.icon)
                .font(.system(size: normalize(28), weight: .semibold))
                .foregroundStyle(lfaStore.gameMode.accentColor)

            // Combo number
            Text("\(lfaStore.combo)")
                .font(.system(size: normalize(72), weight: .black, design: .rounded))
                .foregroundStyle(.colorTextDark)
                .contentTransition(.numericText())
                .animation(.snappy, value: lfaStore.combo)

            Text(lfaStore.combo == 0 ? "TAP TO START" : "COMBO")
                .font(.dmSans(normalize(14), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(3)
        }
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: normalizeWidth(16)) {
            if lfaStore.gameMode.usesClaim {
                // Mini / Classic: Claim button (left) + Tap button (center)
                claimButton
                tapButton
            } else {
                // Laser: Onegetsu activate (left) + Tap (center) + Onegetsu start (right)
                onegetsuActivateButton
                tapButton
                onegetsuStartButton
            }
        }
        .padding(.horizontal, normalizeWidth(24))
    }

    // MARK: - Tap Button (center, all modes)

    private var tapButton: some View {
        Button {
            lfaStore.click()
            haptic.impactOccurred()
            triggerPump()
        } label: {
            ZStack {
                Circle()
                    .fill(lfaStore.gameMode.accentColor)
                    .frame(width: normalizeWidth(72), height: normalizeWidth(72))
                    .shadow(color: lfaStore.gameMode.accentColor.opacity(0.4), radius: 12)

                Image("cryptohighway2")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(36), height: normalizeWidth(36))
                    .foregroundStyle(.colorBackgroundDark)
            }
        }
    }

    // MARK: - Claim Button (Mini / Classic)

    private var claimButton: some View {
        Button {
            guard lfaStore.combo > 0, !lfaVM.comboClaimsLoading else { return }
            haptic.impactOccurred()
            claimCombo()
        } label: {
            VStack(spacing: normalizeHeight(4)) {
                ZStack {
                    Circle()
                        .fill(Color(hex: "FFD700").opacity(lfaStore.combo > 0 ? 0.2 : 0.08))
                        .frame(width: normalizeWidth(56), height: normalizeWidth(56))

                    if lfaVM.comboClaimsLoading {
                        ProgressView()
                            .tint(.colorTextDark)
                    } else {
                        Image(systemName: "dollarsign.circle.fill")
                            .font(.system(size: normalize(26), weight: .semibold))
                            .foregroundStyle(Color(hex: "FFD700").opacity(lfaStore.combo > 0 ? 1 : 0.4))
                    }
                }

                Text("CLAIM")
                    .font(.dmSans(normalize(10), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
            }
        }
        .disabled(lfaStore.combo == 0 || lfaVM.comboClaimsLoading)
    }

    // MARK: - Onegetsu Buttons (Laser)

    private var onegetsuActivateButton: some View {
        Button {
            guard lfaStore.combo > 0 else { return }
            haptic.impactOccurred()
            lfaStore.activateOneGetsuMode()
        } label: {
            ZStack {
                Circle()
                    .fill(Color(hex: "8B5CF6").opacity(0.15))
                    .frame(width: normalizeWidth(56), height: normalizeWidth(56))

                Image("electric")
                    .opacity(lfaStore.combo > 0 ? 1 : 0.4)

                Text("\(lfaStore.combo)X")
                    .font(.system(size: normalize(10), weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .disabled(lfaStore.combo == 0)
    }

    private var onegetsuStartButton: some View {
        Button {
            haptic.impactOccurred()
            lfaStore.startOneGetsuGame { score, mr in
                lfaVM.sumbitScore(score: score, mr: mr) {
                    userVM.getUserWallet(forceRefresh: true)
                }
            }
        } label: {
            ZStack {
                Circle()
                    .fill(Color(hex: "8B5CF6").opacity(lfaStore.isOnegetsuActive ? 0.3 : 0.08))
                    .frame(width: normalizeWidth(56), height: normalizeWidth(56))

                Image(systemName: "scope")
                    .font(.system(size: normalize(24), weight: .semibold))
                    .foregroundStyle(Color(hex: "8B5CF6").opacity(lfaStore.isOnegetsuActive ? 1 : 0.4))
            }
        }
        .disabled(!lfaStore.isOnegetsuActive)
        .background {
            RippleEffect(isActive: lfaStore.isOnegetsuActive)
        }
        .shakeRotation(isActive: lfaStore.isOnegetsuActive, intensity: 10)
    }

    // MARK: - Claim Logic

    private func claimCombo() {
        let finalCombo = lfaStore.combo
        guard finalCombo > 0 else { return }

        lfaVM.comboClaims(combo: finalCombo) {
            // Success: refresh wallet and show feedback
            userVM.getUserWallet(forceRefresh: true)
            claimedCombo = finalCombo
            lfaStore.resetGame()

            withAnimation(.spring(response: 0.3)) {
                showClaimSuccess = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                withAnimation { showClaimSuccess = false }
            }
        }
    }

    // MARK: - Claim Success Overlay

    private var claimSuccessOverlay: some View {
        VStack(spacing: normalizeHeight(8)) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: normalize(48)))
                .foregroundStyle(Color(hex: "2DD4A8"))

            Text("Claimed \(claimedCombo)x Combo!")
                .font(.inter(normalize(18), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text("Reward deposited to wallet")
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.5))
        }
        .padding(normalize(32))
        .background(
            RoundedRectangle(cornerRadius: normalize(20))
                .fill(Color.colorTabBar.opacity(0.95))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(20))
                        .strokeBorder(Color(hex: "2DD4A8").opacity(0.3), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.4), radius: 30)
        )
        .transition(.scale.combined(with: .opacity))
    }

    // MARK: - Pump Animation

    private func triggerPump() {
        pumpScale = 1.12
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.13) {
            pumpScale = 1.0
        }
    }
}

#Preview {
    LFAPlayView()
        .environmentObject(LFAStore())
        .environmentObject(LFAViewModel())
        .environmentObject(UserViewModel())
}
