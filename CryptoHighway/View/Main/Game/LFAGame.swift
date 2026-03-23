//
//  LFAGame.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.12.2025.
//

import SwiftUI

enum AppearanceOption: String, CaseIterable {
    case everywhere = "🌐  Everywhere"
    case signalOnly = "📡  Signal Only"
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

    @AppStorage("lfaScreenPosition") private var selectedScreenPosition: ScreenPositionOption = .bottomCenter
    @AppStorage("lfaAppearanceMode") private var selectedAppearance: AppearanceOption = .signalOnly

    @State private var mrPulse: Bool = false

    var body: some View {
        let best = lfaVM.lfaUserStats?.best
        let last = lfaVM.lfaUserStats?.last

        ZStack {
            Color.colorTabBar
                .ignoresSafeArea()

            VStack(spacing: 0) {

                Header(pageName: "LFA")

                // MARK: STATS Header
                statsHeader

                // MARK: Score Cards
                HStack {
                    LFAScoreView(
                        rank: best?.rank ?? "-",
                        score: best?.score ?? "-"
                    )

                    LFAScoreView(
                        title: "Last Score",
                        colors: [.lfaFirstPurple, .lfaSecondPurple, .lfaThirdPurple],
                        showSun: false,
                        rank: last?.rank ?? "-",
                        score: last?.score ?? "-"
                    )

                    Spacer()

                    // MARK: MR Box
                    mrBox
                }
                .padding(.top, normalizeHeight(16))
                .padding(.horizontal, normalizeWidth(16))

                // MARK: Settings
                LFASelectionCard(
                    title: "APPEARANCE MODE",
                    options: AppearanceOption.allCases,
                    selection: $selectedAppearance
                ) { option in
                    option.rawValue
                }

                LFASelectionCard(
                    title: "SCREEN POSITION",
                    options: ScreenPositionOption.allCases,
                    selection: $selectedScreenPosition
                ) { option in
                    option.rawValue
                }

                Spacer()
            }
        }
        .onAppear {
            lfaVM.getLFAUserStats()
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                mrPulse = true
            }
        }
        .listenToLiveEquity(using: userVM)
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

            // MR value (CPS-based)
            Text(formatMR(lfaStore.cps))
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

    // MARK: - MR Format

    private func formatMR(_ value: Double) -> String {
        if value == 0 { return "—" }
        if value >= 1000 { return "\(Int(value / 1000))K" }
        return String(format: "%.1f", value)
    }
}

#Preview {
    LFAGame()
        .environmentObject(LFAViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(LFAStore())
        .environmentObject(SignalViewModel())
}
