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
    @AppStorage("lfaScreenPosition") private var selectedScreenPosition: ScreenPositionOption = .bottomCenter
    @AppStorage("lfaAppearanceMode") private var selectedAppearance: AppearanceOption = .signalOnly
    var body: some View {
        let best = lfaVM.lfaUserStats?.best
        let last = lfaVM.lfaUserStats?.last

        ZStack {

            Color.colorTabBar
                .ignoresSafeArea()

            VStack(spacing: 0) {

                Header(pageName: "LFA")

                ScoreHeading()

                HStack {
                    Text("🌙 MY STATS")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(.colorTextMutedDark2)
                }
                .opacity(0.5)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(16))

                HStack {
                    LFAScoreView(
                        rank: best?.rank ?? "-",
                        score: best?.score ?? "-"
                    )

                    LFAScoreView(
                        title: "Last Score",
                        colors: [
                            .lfaFirstPurple, .lfaSecondPurple, .lfaThirdPurple,
                        ],
                        showSun: false,
                        rank: last?.rank ?? "-",
                        score: last?.score ?? "-"
                    )

                    Spacer()

                    Text("LFA | Laser Focus! Again.")
                        .font(.dmSans(normalize(16), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                }
                .padding(.top, normalizeHeight(16))
                .padding(.horizontal, normalizeWidth(16))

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
        }
        .listenToLiveEquity(using: userVM)
    }
}

#Preview {
    LFAGame()
        .environmentObject(LFAViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
}
