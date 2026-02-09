import SwiftUI

struct LeaderBoard: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var leaderBoardVM: LeaderBoardViewModel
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
            if context == .cryptoMarket {
                module = .market
            } else {
                module = .market
            }
            
            didBootstrap = true
            applyFilters()
        }
    }

    var body: some View {
            ZStack {
                Color.colorTabBar.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Header(pageName: "Leaderboard") {
                        router.pushProfile(context: .terminal)
                    }
                    
                    ScoreHeading(leaderBoardButton: true)
                    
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
           
    }
}

#Preview {
    LeaderBoard(context: .terminal)
        .environmentObject(LeaderBoardViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(SignalViewModel())
}
