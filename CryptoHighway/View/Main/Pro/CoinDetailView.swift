import SwiftUI

struct CoinDetailView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @StateObject private var binanceVM = BinanceViewModel()
    @StateObject private var statsVM = CoinStatsViewModel()
    @StateObject private var liveFeedVM = LiveFeedViewModel()
    @StateObject private var coinInfoVM = CoinInfoViewModel()
    @StateObject private var itemsVM = ItemsViewModel()

    let symbol: String
    var pairId: String? = nil
    var itemId: String? = nil

    @State private var selectedInterval: String = "1m"
    @State private var isLineChart: Bool = false
    @State private var selectedOption: String = "Terminal"
    @State private var isDescriptionExpanded: Bool = false

    private var isItemContext: Bool { pairId != nil }

    private var wsSymbol: String { symbol + "USDT" }

    // MARK: - Item snapshot values
    private var itemPrice:    Double { Double(marketplaceVM.pairSnapshot?.lastPrice     ?? "") ?? 0 }
    private var itemChange:   Double { Double(marketplaceVM.pairSnapshot?.priceChange24h ?? "") ?? 0 }
    private var itemHigh24:   Double { Double(marketplaceVM.pairSnapshot?.high24h        ?? "") ?? 0 }
    private var itemLow24:    Double { Double(marketplaceVM.pairSnapshot?.low24h         ?? "") ?? 0 }
    private var itemVol24:    Double { Double(marketplaceVM.pairSnapshot?.volume24h      ?? "") ?? 0 }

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
                Arrow_Header(title: "\(symbol)/USDT", buttonVisible: false) {
                    router.pop()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))

                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {

                            Color.clear.frame(height: 1).id("top")

                            CoinValue(
                                price:     isItemContext ? itemPrice  : binanceVM.lastPrice,
                                change:    isItemContext ? itemChange  : binanceVM.dayChange,
                                changePct: isItemContext ? 0           : binanceVM.dayChangePct,
                                high24:    isItemContext ? itemHigh24  : binanceVM.day24High,
                                low24:     isItemContext ? itemLow24   : binanceVM.day24Low,
                                vol24:     isItemContext ? itemVol24   : binanceVM.day24Vol
                            )
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(20))
                            .padding(.bottom, normalizeHeight(16))

                            if !isItemContext {
                                TimeSelect(
                                    selectedTime: $selectedInterval,
                                    isLineChart: $isLineChart
                                )
                                .padding(.horizontal, normalizeWidth(16))

                                TradingChart(
                                    candles: binanceVM.candles,
                                    symbol: wsSymbol,
                                    interval: binanceInterval,
                                    isLineChart: isLineChart
                                )
                                .frame(height: normalizeHeight(260))
                                .padding(.top, normalizeHeight(12))
                            }

                            Section {
                                Group {
                                    switch selectedOption {
                                    case "Overview":
                                        overviewSection
                                    case "Terminal":
                                        VStack {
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

                                            Rectangle()
                                                .frame(height: 1)
                                                .foregroundStyle(
                                                    .colorTextDark.opacity(0.1)
                                                )
                                                .padding(
                                                    .vertical,
                                                    normalizeHeight(20)
                                                )

                                            Text("Token Info")
                                                .font(
                                                    .inter(
                                                        normalize(18),
                                                        weight: .semibold
                                                    )
                                                )
                                                .foregroundStyle(.colorTextDark)
                                                .frame(
                                                    maxWidth: .infinity,
                                                    alignment: .leading
                                                )

                                            HStack {
                                                tokenInfoBox(
                                                    label: router.selectedTerminalTab == .item ? "For Sale" : "Circulating Supply",
                                                    value: router.selectedTerminalTab == .item
                                                        ? (marketplaceVM.pairSnapshot.map { "\($0.availableForSale)" } ?? "-")
                                                        : "-"
                                                )
                                                tokenInfoBox(
                                                    label: router.selectedTerminalTab == .item ? "For Buy" : "Market Cap",
                                                    value: router.selectedTerminalTab == .item
                                                        ? (marketplaceVM.pairSnapshot.map { "\($0.availableForBuy)" } ?? "-")
                                                        : "-"
                                                )
                                            }
                                        }
                                        .padding(
                                            .horizontal,
                                            normalizeWidth(16)
                                        )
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
                router.popToRoot()
                router.navigateToTerminal(isItemContext ? .item : .crypto)
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(16))
            .background(Color.colorTabBar)
        }
        .onChange(of: selectedInterval) { _, _ in
            guard !isItemContext else { return }
            binanceVM.start(
                symbol: wsSymbol,
                interval: binanceInterval,
                backfillLimit: backfillLimit,
                forceRefresh: true
            )
        }
        .onAppear {
            if !isItemContext {
                binanceVM.start(
                    symbol: wsSymbol,
                    interval: binanceInterval,
                    backfillLimit: backfillLimit
                )
                statsVM.load(symbol: wsSymbol)
                coinInfoVM.load(symbol: symbol)
            }
            liveFeedVM.start(symbol: wsSymbol)
            if let pairId {
                marketplaceVM.getPairSnapshot(pairId: pairId)
            }
            if let itemId {
                itemsVM.getItemsById(id: itemId)
            }
        }
        .onDisappear {
            if !isItemContext { binanceVM.stop() }
            liveFeedVM.stop()
        }
        .preference(key: TabBarHiddenKey.self, value: true)
    }

    // MARK: - Overview

    @ViewBuilder
    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("About \(symbol)")
                .font(.inter(normalize(18), weight: .semibold))
                .foregroundStyle(.colorTextDark)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(24))

            let isLoadingDesc = isItemContext ? itemsVM.getItemsByIdLoading : coinInfoVM.isLoading
            let descText: String? = isItemContext ? itemsVM.item?.description : coinInfoVM.description

            if isLoadingDesc {
                ProgressView()
                    .padding(.top, normalizeHeight(16))
                    .frame(maxWidth: .infinity)
            } else if let desc = descText {
                ZStack(alignment: .bottom) {
                    Text(desc)
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                        .multilineTextAlignment(.leading)
                        .lineLimit(isDescriptionExpanded ? nil : 5)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(8))

                    if !isDescriptionExpanded {
                        LinearGradient(
                            colors: [.colorTabBar.opacity(0), .colorTabBar],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: normalizeHeight(48))
                    }
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        isDescriptionExpanded.toggle()
                    }
                } label: {
                    HStack(spacing: normalizeWidth(4)) {
                        Text(isDescriptionExpanded ? "Show Less" : "Read More")
                            .font(.inter(normalize(10), weight: .regular))
                            .foregroundStyle(.brand)

                        Image("CaretDown")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(.brand)
                            .frame(
                                width: normalizeWidth(12),
                                height: normalizeWidth(12)
                            )
                            .rotationEffect(
                                .degrees(isDescriptionExpanded ? 180 : 0)
                            )
                    }
                    .padding(.top, normalizeHeight(4))
                    .padding(.horizontal, normalizeWidth(16))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Token Info Box

    private func tokenInfoBox(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text(label)
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.6))
            Text(value)
                .font(.inter(normalize(15), weight: .semibold))
                .foregroundStyle(.colorTextDark)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(.colorTextDark.opacity(0.05))
        )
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
                        .foregroundStyle(
                            isSelected ? .brand : Color(hex: "5B6C73")
                        )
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
        .environmentObject(MarketPlaceViewModel())
}
