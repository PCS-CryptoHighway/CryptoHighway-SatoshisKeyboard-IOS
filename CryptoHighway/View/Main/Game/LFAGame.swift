//
//  LFAGame.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.12.2025.
//

import SwiftUI

enum AppearanceOption: String, CaseIterable {
    case everywhere = "🌐  Everywhere"
    case signalOnly = "📡  Streak Only"
    case hidden = "🚫  Hidden"
}

enum ScreenPositionOption: String, CaseIterable {
    case topCenter = "⬆️ Top Center"
    case bottomCenter = "⬇️ Bottom Center"
    case leftSide = "⬅️ Left Side"
    case rightSide = "➡️ Right Side"

    var alignment: Alignment {
        switch self {
        case .topCenter: return .top
        case .bottomCenter: return .bottom
        case .leftSide: return .leading
        case .rightSide: return .trailing
        }
    }

    var rotation: Angle {
        switch self {
        case .topCenter, .bottomCenter:
            return .degrees(0)
        case .leftSide:
            return .degrees(-90)
        case .rightSide:
            return .degrees(90)
        }
    }
}

struct LFAGame: View {
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var authVM: AuthViewModel

    @AppStorage("lfaScreenPosition") private var selectedScreenPosition: ScreenPositionOption = .bottomCenter
    @AppStorage("lfaAppearanceMode") private var selectedAppearance: AppearanceOption = .signalOnly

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

                        // MARK: APPEARANCE MODE
                        LFASelectionCard(
                            title: "APPEARANCE MODE",
                            options: AppearanceOption.allCases,
                            selection: $selectedAppearance
                        ) { option in
                            option.rawValue
                        }
                        .padding(.top, normalizeHeight(16))

                        // MARK: SCREEN POSITION
                        LFASelectionCard(
                            title: "SCREEN POSITION",
                            options: ScreenPositionOption.allCases,
                            selection: $selectedScreenPosition
                        ) { option in
                            option.rawValue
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
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                mrPulse = true
            }
        }
        .listenToLiveEquity(using: userVM)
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

    // MARK: - STATS Header

    private var statsHeader: some View {
        VStack(spacing: normalizeHeight(6)) {
            HStack(spacing: normalize(6)) {
                Image(systemName: "sparkles")
                    .font(.system(size: normalize(11), weight: .bold))
                    .foregroundStyle(Color(hex: "FFD700"))

                Text("STATS")
                    .font(.dmSans(normalize(13), weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(hex: "FFD700"),
                                Color(hex: "10b981"),
                                Color(hex: "FFD700"),
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Image(systemName: "sparkles")
                    .font(.system(size: normalize(11), weight: .bold))
                    .foregroundStyle(Color(hex: "10b981"))
            }

            // Gradient divider
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            .clear,
                            Color(hex: "FFD700").opacity(0.8),
                            Color(hex: "10b981"),
                            Color(hex: "FFD700").opacity(0.8),
                            .clear,
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(maxWidth: normalizeWidth(200))
                .shadow(color: Color(hex: "FFD700").opacity(0.4), radius: 4)
        }
        .padding(.top, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
        .opacity(0.5)
    }

    // MARK: - MR Box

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

            Text("—")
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

            Text("LFA | Laser Focus!")
                .font(.dmSans(normalize(6), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.4))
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
