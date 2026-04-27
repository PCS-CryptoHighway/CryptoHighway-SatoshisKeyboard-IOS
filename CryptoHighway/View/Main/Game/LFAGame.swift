//
//  LFAGame.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.12.2025.
//

import SwiftUI

struct LFAGame: View {
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var signalVM: SignalViewModel

    @State private var mrPulse: Bool = false

    @EnvironmentObject var router: MainFlowRouter
    @State private var showInfoSheet = false
    @State private var showPassiveSheet = false

    var body: some View {
        ZStack {
            Color.colorTabBar
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // Header
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        // MARK: STATS
                        statsHeader

                        HStack {
                            LFAScoreView(
                                rank: "-",
                                score: lfaStore.displayScore
                            )

                            LFAScoreView(
                                title: "Last Score",
                                colors: [.lfaFirstPurple, .lfaSecondPurple, .lfaThirdPurple],
                                showSun: false,
                                rank: "-",
                                score: lfaStore.displayCombo
                            )

                            Spacer()
                            mrBox
                        }
                        .padding(.top, normalizeHeight(16))
                        .padding(.horizontal, normalizeWidth(16))

                        // MARK: EQUIPMENT (3 item slots)
                        LFAItemEquipSection()
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(20))

                        // MARK: BADGE PASSIVE
                        if let badgeSlot = lfaVM.badgeSlot(forSlot: 1) {
                            badgePassiveSection(badgeSlot)
                                .padding(.horizontal, normalizeWidth(16))
                                .padding(.top, normalizeHeight(12))
                        }

                        Spacer(minLength: normalizeHeight(20))
                    }
                }

                // MARK: PLAY Button (fixed at bottom)
                Button {
                    lfaStore.configureEquipmentStats(
                        cpsMaxLimit: lfaVM.cpsMaxLimit,
                        mugetsuMultiplier: lfaVM.mugetsuMultiplier,
                        cpsPerTrigger: lfaVM.cpsPerTrigger,
                        hasCPSMaster: lfaVM.hasCPSMaster
                    )
                    router.pushLFAPlay()
                } label: {
                    HStack(spacing: normalizeWidth(10)) {
                        Image(systemName: "scope")
                            .font(.system(size: normalize(20), weight: .bold))
                        Text("PLAY")
                            .font(.inter(normalize(18), weight: .black))
                            .tracking(3)
                    }
                    .foregroundStyle(.colorBackgroundDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(16))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(14))
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "8B5CF6"), Color(hex: "6D28D9")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: Color(hex: "8B5CF6").opacity(0.4), radius: 12)
                    )
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.bottom, normalizeHeight(30))
            }
        }
        .onAppear {
            lfaVM.fetchEquippedItems()
            lfaVM.fetchAllBadgeSlots()
            // MR box reads signalVM.signalProgress.bestPeakAps — fetch
            // if cache empty so the value populates on first entry.
            if signalVM.signalProgress == nil {
                signalVM.fetchSignalProgress()
            }
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                mrPulse = true
            }
        }
        .listenToLiveEquity(using: userVM)
        .pageTitle("LFA Equipment")
        .sheet(isPresented: $showInfoSheet) {
            LFATutorialView()
        }
        .confirmationDialog(
            "Select Badge Passive",
            isPresented: $showPassiveSheet,
            titleVisibility: .visible
        ) {
            if let badgeSlot = lfaVM.badgeSlot(forSlot: 1) {
                ForEach(badgeSlot.availablePassives, id: \.self) { passive in
                    Button(passive) {
                        lfaVM.selectPassive(slot: 1, itemCode: passive) {
                            lfaVM.fetchAllBadgeSlots()
                        }
                    }
                }
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: - Badge Passive Section

    private func badgePassiveSection(_ slot: BadgeSlot) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack {
                Text("BADGE PASSIVE")
                    .font(.dmSans(normalize(11), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .tracking(1.5)
                Spacer()
                if slot.setComplete {
                    Text("P.\(slot.paragon)")
                        .font(.dmSans(normalize(11), weight: .bold))
                        .foregroundStyle(Color(hex: slot.frameColor))
                }
            }

            Button { showPassiveSheet = true } label: {
                HStack(spacing: normalizeWidth(10)) {
                    Image(systemName: "sparkles")
                        .font(.system(size: normalize(16), weight: .semibold))
                        .foregroundStyle(Color(hex: slot.frameColor))

                    if let passive = slot.selectedPassive {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(passive)
                                .font(.inter(normalize(13), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                            if let passives = slot.passives {
                                let display = passives.map { "\($0.key): \(String(format: "%.0f", $0.value))" }.joined(separator: ", ")
                                Text(display)
                                    .font(.dmSans(normalize(10), weight: .medium))
                                    .foregroundStyle(Color(hex: slot.frameColor).opacity(0.8))
                            }
                        }
                    } else {
                        Text(slot.setComplete ? "Tap to select passive" : "Equip 3 items to unlock")
                            .font(.inter(normalize(13), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.5))
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(12)))
                        .foregroundStyle(.colorTextDark.opacity(0.3))
                }
                .padding(normalizeWidth(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(10))
                        .fill(Color(hex: slot.frameColor).opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(10))
                                .strokeBorder(Color(hex: slot.frameColor).opacity(0.2), lineWidth: 1)
                        )
                )
            }
            .disabled(!slot.setComplete)
        }
    }

    // MARK: - STATS Header — Laser Focus Line + Tutorial entry

    private var statsHeader: some View {
        ZStack {
            VStack(spacing: normalizeHeight(6)) {
                Text("STATS")
                    .font(.dmSans(normalize(11), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.3))
                    .tracking(4)

                // Laser Focus Line
                LaserFocusLine(pulse: mrPulse)
                    .frame(maxWidth: normalizeWidth(220))
            }

            // Tutorial entry — info button on the trailing edge.
            // The sheet was declared but never reachable in this view; users
            // had to enter LFAPlayView and tap its info icon. Surfacing it
            // here too lets the Side-Navigator → Laser Focus Again row open
            // a populated stats screen + the in-game How to Play.
            HStack {
                Spacer()
                Button {
                    hapticFeedback()
                    showInfoSheet = true
                } label: {
                    Image(systemName: "info.circle")
                        .font(.system(size: normalize(15), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.55))
                        .frame(width: normalizeWidth(34), height: normalizeWidth(34))
                        .background(
                            Circle()
                                .fill(Color(hex: "0A1128").opacity(0.5))
                                .overlay(
                                    Circle()
                                        .strokeBorder(Color(hex: "2DD4A8").opacity(0.18), lineWidth: 0.5)
                                )
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - MR Box

    /// MR (Match Rating) — kullanıcının en yüksek peak APS değeri (effort metric).
    /// signalVM.signalProgress.bestPeakAps WS sync ile güncel kalır; veri yoksa "—".
    private var mrValue: String {
        guard let best = signalVM.signalProgress?.bestPeakAps, best > 0 else {
            return "—"
        }
        return "\(Int(best.rounded()))"
    }

    private var mrBox: some View {
        VStack(spacing: normalizeHeight(4)) {
            HStack(spacing: 4) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: normalize(7), weight: .medium))
                    .foregroundStyle(Color(hex: "f97316"))

                Text("MR")
                    .font(.dmSans(normalize(7), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.7))
                    .textCase(.uppercase)
            }

            Text(mrValue)
                .font(.dmSans(normalize(18), weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(hex: "fb923c"),
                            Color(hex: "fbbf24"),
                            Color(hex: "fb923c"),
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .contentTransition(.numericText())

            Text("Laser Focus Again")
                .font(.dmSans(normalize(6), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.4))

            // Mini laser accent
            Rectangle()
                .fill(Color.white.opacity(mrPulse ? 0.25 : 0.08))
                .frame(width: normalizeWidth(40), height: 0.5)
                .shadow(color: .white.opacity(mrPulse ? 0.2 : 0.05), radius: 2)
        }
        .padding(.vertical, normalizeHeight(10))
        .padding(.horizontal, normalizeWidth(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(10))
                .fill(Color.white.opacity(mrPulse ? 0.12 : 0.07))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(10))
                        .strokeBorder(Color.white.opacity(mrPulse ? 0.25 : 0.12), lineWidth: 1)
                )
        )
        .shadow(
            color: Color.white.opacity(mrPulse ? 0.18 : 0.06),
            radius: mrPulse ? 14 : 6
        )
    }
}

#Preview {
    LFAGame()
        .environmentObject(LFAViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(LFAStore())
        .environmentObject(MainFlowRouter())
}
