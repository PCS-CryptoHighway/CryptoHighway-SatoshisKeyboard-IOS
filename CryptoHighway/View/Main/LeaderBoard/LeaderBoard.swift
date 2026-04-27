import SwiftUI

struct LeaderBoard: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var leaderBoardVM: LeaderBoardViewModel
    @EnvironmentObject var authVM: AuthViewModel
    let context: PageContext

    // UI state
    @State private var period: LBPeriod = .daily
    @State private var module: LBModule = .market
    @State private var silkroadIconVisibility: Bool = true
    @State private var cryptoIconVisibility: Bool = false
    @State private var didBootstrap = false

    private func applyFilters() {
        let result = LeaderBoardQueryBuilder.buildQueries(
            sourceIsCrypto: (context == .cryptoMarket),
            period: period,
            module: module
        )
        leaderBoardVM.setFilters(title: result.title, queries: result.queries)
    }
    
    private func setupInitialState() {
        if !didBootstrap {
            // Context'e göre default module pre-select.
            // .lfa context: TopNavigatorBar tap (live sync bar) + Side-Navigator → Leaderboards.
            // .cryptoMarket context: Pro tab post-launch.
            // default: LFA-only launch'ta tek active leaderboard `.lfa` (plan §16);
            // trading-pair `.market` post-launch açılınca buraya geri döner.
            switch context {
            case .lfa:           module = .lfa
            case .cryptoMarket:  module = .market
            default:             module = .lfa
            }

            didBootstrap = true
            applyFilters()
        }
    }

    var body: some View {
            ZStack {
                Color.colorTabBar.ignoresSafeArea()

                // Sci-fi starfield backdrop — subtle behind the leaderboard
                // for "Hall of Fame" cosmic mood. Yellow/amber accent for
                // the trophy theme.
                VStack(spacing: 0) {
                    StarfieldBackdrop(
                        starCount: 50,
                        height: normalizeHeight(180),
                        accent: Color(hex: "FFD700")
                    )
                    Spacer()
                }
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                    // HUD-style title strip
                    HStack(spacing: 6) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: normalize(13), weight: .bold))
                            .foregroundStyle(Color(hex: "FFD700"))
                        Text("◇  HALL OF FAME  ◇")
                            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                            .foregroundStyle(Color(hex: "FFD700"))
                            .tracking(2.5)
                    }
                    .padding(.top, normalizeHeight(8))

                    ZStack(alignment: .top) {
                        // Liste
                        LeaderBoardListView(module: module)
                            .padding(.top, normalizeHeight(60))
                            .padding(.bottom, normalizeHeight(72))

                        // Filtre bar
                        LeaderBoardFilterBar(
                            sourceIsCrypto: (context == .cryptoMarket),
                            period: $period,
                            module: $module,
                            silkroadIconVisibility: $silkroadIconVisibility,
                            cryptoIconVisibility: $cryptoIconVisibility,
                            onChanged: { applyFilters() }
                        )
                    }

                    Spacer()
                }
            }
            .ignoresSafeArea(edges: .bottom)
            .onAppear {
                setupInitialState()
            }
            .listenToLiveEquity(using: userVM)
            .pageTitle("Leaderboard")
    }
}

#Preview {
    LeaderBoard(context: .terminal)
        .environmentObject(LeaderBoardViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(SignalViewModel())
}
