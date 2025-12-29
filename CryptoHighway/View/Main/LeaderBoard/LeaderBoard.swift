import SwiftUI

struct LeaderBoard: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var leaderBoardVM: LeaderBoardViewModel
    let source: MainTabView.SuiteMode

    // Başlangıç değerleri source’a göre
    init(source: MainTabView.SuiteMode) {
        self.source = source
        _period = State(initialValue: .daily)
        _module = State(
            initialValue: source == .crypto ? .cryptoMarket : .market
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
            sourceIsCrypto: (source == .crypto),
            period: period,
            module: module
        )
        leaderBoardVM.setFilters(title: result.title, queries: result.queries)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorBackgroundDark.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Header(pageName: "Leaderboard") {
                        router.pushProfile(from: source)
                    }
                    
                    ScoreHeading(leaderBoardButton: true)
                    
                    ZStack(alignment: .top) {
                        // Liste
                        LeaderBoardListView(module: module)
                            .padding(.top, normalizeHeight(60))
                            .padding(.bottom, normalizeHeight(72))
                        
                        // Filtre bar
                        LeaderBoardFilterBar(
                            sourceIsCrypto: (source == .crypto),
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
    LeaderBoard(source: .crypto)
        .environmentObject(LeaderBoardViewModel())
        .environmentObject(UserViewModel())
}
