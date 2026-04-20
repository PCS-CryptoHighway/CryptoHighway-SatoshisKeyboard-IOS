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

    @StateObject private var tycoonVM = TycoonViewModel()

    @State private var pumpScale: CGFloat = 1.0
    @State private var showOmegatsuResult = false
    @State private var showTutorial = false
    @State private var showItemDrop = false
    @State private var dropItem: LFADropInfo? = nil
    @State private var dropTier: ItemTier = .standard
    @State private var showHarvestSheet = false

    private let haptic = UIImpactFeedbackGenerator(style: .medium)
    private let heavyHaptic = UIImpactFeedbackGenerator(style: .heavy)

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top-Navigator
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                // LFA sub-header (info + settings)
                HStack {
                    Text("LFA")
                        .font(.dmSans(normalize(18), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                    Spacer()
                    HStack(spacing: normalizeWidth(12)) {
                        Button { showHarvestSheet = true } label: {
                            Image(systemName: "leaf.fill")
                                .font(.system(size: normalize(18), weight: .medium))
                                .foregroundStyle(Color(hex: "2DD4A8").opacity(0.8))
                        }
                        Button { showTutorial = true } label: {
                            Image(systemName: "info.circle")
                                .font(.system(size: normalize(18), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.6))
                        }
                        Button { router.pushLFACoreSettings() } label: {
                            Image(systemName: "gearshape")
                                .font(.system(size: normalize(18), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.6))
                        }
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(8))

                // Game area: tap = Normal, swipe = Dash
                gameArea
                    .contentShape(Rectangle())
                    .onTapGesture {
                        lfaStore.sendNormal()
                        haptic.impactOccurred()
                        triggerPump()
                    }
                    .gesture(
                        DragGesture(minimumDistance: 30)
                            .onEnded { _ in
                                lfaStore.sendDash()
                                heavyHaptic.impactOccurred()
                                triggerPump()
                            }
                    )

                // Action buttons
                actionButtons
                    .padding(.bottom, normalizeHeight(40))
            }

            // Slash FX overlay
            LFASlashOverlay()

            // Omegatsu result overlay
            if showOmegatsuResult, let result = lfaStore.omegatsuResult {
                omegatsuResultOverlay(result)
            }

            // Item Drop Popup (tier-based animation)
            if showItemDrop, let drop = dropItem {
                ItemDropPopup(
                    dropType: DropType.from(tier: dropTier),
                    itemName: drop.itemName,
                    tier: dropTier,
                    onDismiss: {
                        showItemDrop = false
                        dropItem = nil
                    }
                )
                .zIndex(100)
            }
        }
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
        .onChange(of: lfaStore.lastP1xEarned) { _, earned in
            if earned != "0" {
                NotificationCenter.default.post(
                    name: .showInAppToast,
                    object: nil,
                    userInfo: ["title": "Ultimate Reward", "message": "+\(earned) P1X", "icon": "bolt.circle.fill", "color": "2DD4A8"]
                )
                lfaStore.lastP1xEarned = "0"
            }
        }
        .onChange(of: lfaStore.omegatsuResult) { _, result in
            if let result {
                withAnimation(.spring(response: 0.3)) {
                    showOmegatsuResult = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    withAnimation { showOmegatsuResult = false }
                    lfaStore.omegatsuResult = nil
                    userVM.getUserWallet(forceRefresh: true)

                    // Show item drop popup if there's a drop
                    if let drop = result.drop {
                        let tier = TierDisplayInfo.from(internalLevel: drop.level).tier
                        self.dropItem = drop
                        self.dropTier = tier
                        withAnimation(.spring(response: 0.3)) {
                            self.showItemDrop = true
                        }
                    }
                }
            }
        }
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
            Image(systemName: "bolt.fill")
                .font(.system(size: normalize(28), weight: .semibold))
                .foregroundStyle(Color(hex: "2DD4A8"))

            Text(lfaStore.displayCombo)
                .font(.system(size: normalize(72), weight: .black, design: .rounded))
                .foregroundStyle(.colorTextDark)
                .contentTransition(.numericText())
                .animation(.snappy, value: lfaStore.rawCombo)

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

    private var normalButton: some View {
        Button {
            lfaStore.sendNormal()
            haptic.impactOccurred()
            triggerPump()
        } label: {
            ZStack {
                Circle()
                    .fill(Color(hex: "2DD4A8"))
                    .frame(width: normalizeWidth(72), height: normalizeWidth(72))
                    .shadow(color: Color(hex: "2DD4A8").opacity(0.4), radius: 12)

                Image("cryptohighway2")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(36), height: normalizeWidth(36))
                    .foregroundStyle(.colorBackgroundDark)
            }
        }
    }

    // MARK: - Ultimate Button (left) — after Normal/Dash, consumes combo

    private var ultimateButton: some View {
        Button {
            heavyHaptic.impactOccurred()
            lfaStore.sendUltimate()
        } label: {
            ZStack {
                Circle()
                    .fill(Color(hex: "F59E0B").opacity(lfaStore.canUltimate ? 0.3 : 0.08))
                    .frame(width: normalizeWidth(56), height: normalizeWidth(56))

                Image(systemName: "bolt.trianglebadge.exclamationmark.fill")
                    .font(.system(size: normalize(22), weight: .semibold))
                    .foregroundStyle(Color(hex: "F59E0B").opacity(lfaStore.canUltimate ? 1 : 0.3))
            }
        }
        .disabled(!lfaStore.canUltimate)
        .background {
            if lfaStore.canUltimate {
                RippleEffect(isActive: true)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: lfaStore.canUltimate)
    }

    // MARK: - Right Button — Onegetsu normally, Omegatsu after Ultimate

    private var rightButton: some View {
        Button {
            heavyHaptic.impactOccurred()
            if lfaStore.canOmegatsu {
                lfaStore.sendOmegatsu()
            } else {
                lfaStore.sendOnegetsu()
            }
        } label: {
            ZStack {
                Circle()
                    .fill(lfaStore.canOmegatsu
                          ? Color(hex: "8B5CF6").opacity(0.3)
                          : Color(hex: "8B5CF6").opacity(0.08))
                    .frame(width: normalizeWidth(56), height: normalizeWidth(56))

                if lfaStore.canOmegatsu {
                    Image(systemName: "scope")
                        .font(.system(size: normalize(24), weight: .semibold))
                        .foregroundStyle(Color(hex: "8B5CF6"))
                } else {
                    Image("electric")
                        .opacity(lfaStore.rawCombo != "0" ? 1 : 0.4)
                }
            }
        }
        .background {
            if lfaStore.canOmegatsu {
                RippleEffect(isActive: true)
            }
        }
        .shakeRotation(isActive: lfaStore.canOmegatsu, intensity: 10)
        .animation(.easeInOut(duration: 0.3), value: lfaStore.canOmegatsu)
    }

    // MARK: - Omegatsu Result Overlay

    private func omegatsuResultOverlay(_ result: LFAOmegatsuResult) -> some View {
        VStack(spacing: normalizeHeight(12)) {
            // Header
            Image(systemName: "bolt.circle.fill")
                .font(.system(size: normalize(48)))
                .foregroundStyle(tierColor(result.dropTier))

            Text("OMEGATSU COMPLETE")
                .font(.inter(normalize(14), weight: .black))
                .foregroundStyle(.colorTextDark)
                .tracking(2)

            // Score + Peak APS
            HStack(spacing: normalizeWidth(20)) {
                VStack(spacing: 2) {
                    Text("SCORE")
                        .font(.dmSans(normalize(9), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                    Text(result.displayScore)
                        .font(.inter(normalize(22), weight: .black))
                        .foregroundStyle(.colorTextDark)
                }

                VStack(spacing: 2) {
                    Text("PEAK APS")
                        .font(.dmSans(normalize(9), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                    Text(result.peakAPS)
                        .font(.inter(normalize(18), weight: .bold))
                        .foregroundStyle(Color(hex: "f97316"))
                }
            }

            // Drop Tier
            HStack(spacing: normalizeWidth(6)) {
                Circle()
                    .fill(tierColor(result.dropTier))
                    .frame(width: 8, height: 8)
                Text(result.dropTier.uppercased())
                    .font(.inter(normalize(12), weight: .black))
                    .foregroundStyle(tierColor(result.dropTier))
                    .tracking(1)
                Text("DROP")
                    .font(.dmSans(normalize(10), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
            }

            // Drop Item
            if let drop = result.drop {
                let itemTier = TierDisplayInfo.from(internalLevel: drop.level).tier
                HStack(spacing: normalizeWidth(10)) {
                    TierFrameView(tier: itemTier, size: .small) {
                        AsyncImage(url: URL(string: drop.imageUrl)) { image in
                            image.resizable().scaledToFit()
                        } placeholder: {
                            Image(systemName: "shield.fill")
                                .foregroundStyle(itemTier.nameColor)
                        }
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(formatItemName(drop.itemName, level: drop.level))
                            .font(.inter(normalize(13), weight: .bold))
                            .foregroundStyle(itemTier.nameColor)
                        Text(drop.tierDisplay)
                            .font(.dmSans(normalize(10), weight: .bold))
                            .foregroundStyle(itemTier.nameColor.opacity(0.8))
                    }
                }
                .padding(normalizeWidth(10))
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(itemTier.nameColor.opacity(0.08))
                )
            }
        }
        .padding(normalize(24))
        .background(
            RoundedRectangle(cornerRadius: normalize(20))
                .fill(Color.colorTabBar.opacity(0.95))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(20))
                        .strokeBorder(tierColor(result.dropTier).opacity(0.3), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.4), radius: 30)
        )
        .transition(.scale.combined(with: .opacity))
    }

    private func tierColor(_ tier: String) -> Color {
        switch tier {
        case "Primal": return Color(hex: "FF0000")
        case "Ancient": return Color(hex: "FF4500")
        case "Paragon": return Color(hex: "FFD700")
        case "Normal": return Color(hex: "C0C0C0")
        case "Basic": return Color(hex: "808080")
        default: return Color(hex: "8B5CF6")
        }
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
