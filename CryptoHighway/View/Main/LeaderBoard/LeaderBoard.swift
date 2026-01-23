import SwiftUI

struct LeaderBoard: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var leaderBoardVM: LeaderBoardViewModel
    let context: PageContext

    // Başlangıç değerleri source’a göre
    init(context: PageContext) {
        self.context = context
        _period = State(initialValue: .daily)
        _module = State(
            initialValue: context == .cryptoMarket ? .market : .market
        )
    }

    // UI state
    @State private var period: LBPeriod
    @State private var module: LBModule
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

    var body: some View {
        GeometryReader { geo in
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
            .onAppear {
                DispatchQueue.main.async {
                    guard !didBootstrap else { return }
                    didBootstrap = true
                    applyFilters()
                }
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }
}

#Preview {
    LeaderBoard(context: .terminal)
        .environmentObject(LeaderBoardViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(SignalViewModel())
}
