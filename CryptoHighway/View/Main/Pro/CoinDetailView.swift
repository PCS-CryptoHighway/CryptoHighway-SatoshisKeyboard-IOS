import SwiftUI

struct CoinDetailView: View {
    @EnvironmentObject var router: MainFlowRouter
    @StateObject private var binanceVM = BinanceViewModel()
    @StateObject private var statsVM = CoinStatsViewModel()
    @StateObject private var liveFeedVM = LiveFeedViewModel()

    let symbol: String

    @State private var selectedInterval: String = "1m"
    @State private var isLineChart: Bool = false
    @State private var selectedOption: String = "Live Feed"

    private var wsSymbol: String { symbol + "USDT" }

    private var binanceInterval: String {
        switch selectedInterval {
        case "1D": return "1d"
        case "1W": return "1w"
        case "ALL": return "1w"
        default: return selectedInterval
        }
    }

    private var backfillLimit: Int {
        switch selectedInterval {
        case "1s": return 600
        case "1m": return 480
        case "3m": return 160
        case "5m": return 100
        case "15m": return 200
        case "30m": return 200
        case "1h": return 504
        case "2h": return 252
        case "4h": return 480
        case "6h": return 320
        case "12h": return 160
        case "1D": return 500
        case "1W": return 100
        case "ALL": return 1000
        default: return 200
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                Arrow_Header(title: "\(symbol)/USDT") {
                    router.pop()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))

                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {

                            Color.clear.frame(height: 1).id("top")

                            CoinValue(
                                price: binanceVM.lastPrice,
                                change: binanceVM.dayChange,
                                changePct: binanceVM.dayChangePct,
                                high24: binanceVM.day24High,
                                low24: binanceVM.day24Low,
                                vol24: binanceVM.day24Vol
                            )
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(20))

                            TimeSelect(
                                selectedTime: $selectedInterval,
                                isLineChart: $isLineChart
                            )
                            .padding(.top, normalizeHeight(16))
                            .padding(.horizontal, normalizeWidth(16))

                            TradingChart(
                                candles: binanceVM.candles,
                                symbol: wsSymbol,
                                interval: binanceInterval,
                                isLineChart: isLineChart
                            )
                            .frame(height: normalizeHeight(260))
                            .padding(.top, normalizeHeight(12))

                            Section {
                                Group {
                                    switch selectedOption {
                                    case "Overview":
                                        EmptyView()
                                    case "Terminal":
                                        CoinStatsCard(
                                            change5m: statsVM.change5m,
                                            change1h: statsVM.change1h,
                                            change6h: statsVM.change6h,
                                            change24h: statsVM.change24h,
                                            vol5m: statsVM.vol5m,
                                            netVol: statsVM.netVol,
                                            buyRatio: statsVM.buyRatio,
                                            travers24h: statsVM.travers24h
                                        )
                                        .padding(.horizontal, normalizeWidth(16))
                                    case "Live Feed":
                                        LiveFeedView(
                                            trades: liveFeedVM.trades,
                                            symbol: symbol
                                        )
                                    default:
                                        EmptyView()
                                    }
                                }
                                .animation(.none, value: selectedOption)
                            } header: {
                                coinDetailOptions
                                    .padding(.horizontal, normalizeWidth(16))
                                    .padding(.bottom, normalizeWidth(8))
                                    .background(Color.colorTabBar)
                            }
                        }
                    }
                    .onChange(of: selectedOption) { _, _ in
                        withAnimation {
                            proxy.scrollTo("top", anchor: .top)
                        }
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            CustomButton(
                title: "Trade",
                bgColor: .brand,
                textColor: .colorBlack,
                cornerRadius: 12
            ) {
                router.navigateToTerminal(.crypto)
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(16))
            .background(Color.colorTabBar)
        }
        .onChange(of: selectedInterval) { _, _ in
            binanceVM.start(
                symbol: wsSymbol,
                interval: binanceInterval,
                backfillLimit: backfillLimit,
                forceRefresh: true
            )
        }
        .onAppear {
            binanceVM.start(
                symbol: wsSymbol,
                interval: binanceInterval,
                backfillLimit: backfillLimit
            )
            statsVM.load(symbol: wsSymbol)
            liveFeedVM.start(symbol: wsSymbol)
        }
        .onDisappear {
            binanceVM.stop()
            liveFeedVM.stop()
        }
        .preference(key: TabBarHiddenKey.self, value: true)
    }

    // MARK: - Options Header

    private var coinDetailOptions: some View {
        HStack(spacing: normalizeWidth(4)) {
            ForEach(["Overview", "Terminal", "Live Feed"], id: \.self) { opt in
                let isSelected = selectedOption == opt
                Button {
                    hapticFeedback()
                    selectedOption = opt
                } label: {
                    Text(opt)
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(isSelected ? .brand : Color(hex: "5B6C73"))
                        .padding(.horizontal, normalizeWidth(10))
                        .padding(.vertical, normalizeHeight(8))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .fill(isSelected ? .brand.opacity(0.1) : .clear)
                        )
                }
            }
            Spacer()
        }
    }
}

#Preview {
    CoinDetailView(symbol: "SOL")
        .environmentObject(MainFlowRouter())
}
