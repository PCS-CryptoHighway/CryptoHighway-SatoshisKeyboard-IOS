import SwiftUI

struct ProView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @EnvironmentObject var binanceVM: BinanceViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var realTimeVM: RealTimeViewModel

    // Search
    @State private var headerTab: Int = 0
    @State private var isSearchActive: Bool = false
    @FocusState private var searchFocused: Bool

    @State private var searchText: String = ""
    @State private var sortAscending: Bool = false

    private var pairsSortedByVolume: [PairData] {
        marketplaceVM.pairs.sorted {
            let a = Double($0.volume24h) ?? 0
            let b = Double($1.volume24h) ?? 0
            return sortAscending ? a < b : a > b
        }
    }

    private var filteredPairs: [PairData] {
        guard !searchText.isEmpty else { return pairsSortedByVolume }
        return pairsSortedByVolume.filter {
            $0.baseItemName.localizedCaseInsensitiveContains(searchText) ||
            $0.quoteAsset.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredTickers: [Ticker24h] {
        let base = searchText.isEmpty
            ? binanceVM.allTickers
            : binanceVM.allTickers.filter { $0.symbol.localizedCaseInsensitiveContains(searchText) }
        return base.sorted {
            let a = Double($0.quoteVolume) ?? 0
            let b = Double($1.quoteVolume) ?? 0
            return sortAscending ? a < b : a > b
        }
    }

    private var searchPrompt: String {
        switch router.selectedTerminalTab {
        case .item:   return "Search items..."
        case .crypto: return "Search coins..."
        default:      return ""
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HeaderView(
                selectedTab: $headerTab,
                avatarUrl: authVM.user?.avatarUrl ?? "",
                isHidden: true,
                showHistory: false
            )

            HStack(alignment: .center) {
                ProTabs(selectedTab: $router.selectedTerminalTab)

                if router.selectedTerminalTab != .signal {
                    Button {
                        sortAscending.toggle()
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.system(size: normalize(14), weight: .medium))
                            .foregroundStyle(sortAscending ? .brand : .colorTextDark)
                            .padding(.horizontal, normalizeWidth(8))
                            .padding(.vertical, normalizeHeight(8))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(10))
                                    .foregroundStyle(.colorBlack.opacity(0.2))
                            )
                    }

                    Button {
                        isSearchActive = true
                        searchFocused = true
                    } label: {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: normalize(14), weight: .medium))
                            .foregroundStyle(.colorTextDark)
                            .padding(.horizontal, normalizeWidth(8))
                            .padding(.vertical, normalizeHeight(8))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(10))
                                    .foregroundStyle(.colorBlack.opacity(0.2))
                            )
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(8))

            if router.selectedTerminalTab == .item {
                if marketplaceVM.isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(filteredPairs) { pair in
                                Button {
                                    router.pushCoinDetail(symbol: pair.baseItemName, pairId: pair.id, itemId: pair.baseItemId)
                                } label: {
                                    PairRowItem(pair: pair)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.top, normalizeHeight(12))
                        .padding(.bottom, normalizeHeight(16))
                    }
                    .padding(.horizontal, normalizeWidth(16))
                }
            } else if router.selectedTerminalTab == .crypto {
                if binanceVM.isLoadingTickers {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(filteredTickers, id: \.symbol) { ticker in
                                let baseSymbol = ticker.symbol.hasSuffix("USDT")
                                    ? String(ticker.symbol.dropLast(4))
                                    : ticker.symbol
                                Button {
                                    router.pushCoinDetail(symbol: baseSymbol)
                                } label: {
                                    CryptoTickerRow(ticker: ticker)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.top, normalizeHeight(12))
                        .padding(.bottom, normalizeHeight(16))
                    }
                    .padding(.horizontal, normalizeWidth(16))
                }
            } else if router.selectedTerminalTab == .signal {
                ZStack {
                    MatrixRainView()
                        .ignoresSafeArea()
                    TypewriterTextView()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.colorTabBar)
        .safeAreaInset(edge: .bottom) {
            if isSearchActive {
                HStack(spacing: normalizeWidth(8)) {
                    HStack(spacing: normalizeWidth(8)) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.secondary)

                        TextField(searchPrompt, text: $searchText)
                            .focused($searchFocused)

                        if !searchText.isEmpty {
                            Button { searchText = "" } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.colorTextDark.opacity(0.4))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(12))
                    .background {
                        if #available(iOS 26.0, *) {
                            RoundedRectangle(cornerRadius: 100)
                                .glassEffect()
                        } else {
                            RoundedRectangle(cornerRadius: 100)
                                .fill(Color(UIColor.secondarySystemBackground))
                        }
                    }

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            searchText = ""
                            isSearchActive = false
                            searchFocused = false
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .resizable()
                            .frame(width: normalizeWidth(18), height: normalizeWidth(18))
                            .foregroundStyle(.colorTextDark.opacity(0.4))
                            .padding(.vertical, normalizeHeight(14))
                            .padding(.horizontal, normalizeWidth(14))
                            .background {
                                if #available(iOS 26.0, *) {
                                    Circle()
                                        .glassEffect()
                                } else {
                                    Circle()
                                        .fill(Color(UIColor.secondarySystemBackground))
                                }
                            }
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(10))
                .background(.clear)
            }
        }
        .onChange(of: router.selectedTerminalTab) { _, _ in
            searchText = ""
            isSearchActive = false
            searchFocused = false
            sortAscending = false
        }
        .onAppear {
            if marketplaceVM.pairs.isEmpty {
                marketplaceVM.getPairs()
            }
            if binanceVM.allTickers.isEmpty {
                binanceVM.fetchAllTickers()
            }
        }
    }
}

#Preview {
    ProView()
}
