//
//  LFAModeSelectionView.swift
//  CryptoHighway
//

import SwiftUI

struct LFAModeSelectionView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var userVM: UserViewModel

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                Header(pageName: "LFA Game")

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(16)) {

                        // Title
                        VStack(spacing: normalizeHeight(6)) {
                            Text("SELECT MODE")
                                .font(.dmSans(normalize(13), weight: .bold))
                                .foregroundStyle(.colorTextDark.opacity(0.5))
                                .tracking(2)

                            Text("Choose your game mode")
                                .font(.inter(normalize(14), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.7))
                        }
                        .padding(.top, normalizeHeight(20))

                        // Mode cards
                        ForEach(LFAGameMode.allCases) { mode in
                            LFAModeCard(mode: mode) {
                                selectMode(mode)
                            }
                        }

                        // Stats summary
                        if let stats = lfaVM.lfaUserStats {
                            statsSection(stats)
                                .padding(.top, normalizeHeight(8))
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.bottom, normalizeHeight(40))
                }
            }
        }
        .onAppear {
            lfaVM.getLFAUserStats()
            lfaVM.fetchEquippedItems()
        }
    }

    private func selectMode(_ mode: LFAGameMode) {
        lfaStore.gameMode = mode
        // Configure equipment stats before starting
        lfaStore.configureEquipmentStats(
            cpsMaxLimit: lfaVM.cpsMaxLimit,
            mugetsuMultiplier: lfaVM.mugetsuMultiplier,
            cpsPerTrigger: lfaVM.cpsPerTrigger,
            hasCPSMaster: lfaVM.hasCPSMaster
        )
        lfaStore.resetGame()
        router.pushLFAPlay()
    }

    @ViewBuilder
    private func statsSection(_ stats: LFAStats) -> some View {
        VStack(spacing: normalizeHeight(10)) {
            HStack(spacing: normalize(6)) {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: normalize(11), weight: .bold))
                    .foregroundStyle(Color(hex: "FFD700"))
                Text("YOUR STATS")
                    .font(.dmSans(normalize(11), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
                    .tracking(1.5)
            }

            HStack(spacing: normalizeWidth(12)) {
                statPill(label: "Best", value: stats.best.score)
                statPill(label: "Last", value: stats.last.score)
                statPill(label: "MR", value: stats.best.mr)
            }
        }
        .padding(.vertical, normalizeHeight(14))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }

    private func statPill(label: String, value: String) -> some View {
        VStack(spacing: normalizeHeight(4)) {
            Text(label.uppercased())
                .font(.dmSans(normalize(9), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.4))
            Text(value)
                .font(.dmSans(normalize(16), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Mode Card

private struct LFAModeCard: View {
    let mode: LFAGameMode
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: normalizeWidth(16)) {
                // Icon circle
                ZStack {
                    Circle()
                        .fill(mode.accentColor.opacity(0.15))
                        .frame(width: normalizeWidth(52), height: normalizeWidth(52))

                    Image(systemName: mode.icon)
                        .font(.system(size: normalize(22), weight: .semibold))
                        .foregroundStyle(mode.accentColor)
                }

                // Text
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    Text(mode.rawValue)
                        .font(.inter(normalize(18), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    Text(mode.subtitle)
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.5))

                    // Endpoint hint
                    Text(mode.usesClaim ? "Combo → Claim" : "Score → Leaderboard")
                        .font(.dmSans(normalize(10), weight: .semibold))
                        .foregroundStyle(mode.accentColor.opacity(0.8))
                        .padding(.horizontal, normalize(8))
                        .padding(.vertical, normalize(3))
                        .background(
                            Capsule()
                                .fill(mode.accentColor.opacity(0.1))
                        )
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark.opacity(0.3))
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalizeHeight(18))
            .background(
                RoundedRectangle(cornerRadius: normalize(14))
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(14))
                            .strokeBorder(mode.accentColor.opacity(0.15), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

#Preview {
    LFAModeSelectionView()
        .environmentObject(MainFlowRouter())
        .environmentObject(LFAStore())
        .environmentObject(LFAViewModel())
        .environmentObject(UserViewModel())
}
