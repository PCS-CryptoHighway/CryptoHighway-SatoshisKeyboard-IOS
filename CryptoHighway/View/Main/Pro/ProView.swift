import SwiftUI

struct ProView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @EnvironmentObject var binanceVM: BinanceViewModel
    @EnvironmentObject var gamesVM: GamesViewModel
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var userVM: UserViewModel

    // Search
    @State private var isSearchActive: Bool = false
    @FocusState private var searchFocused: Bool

    // Caravan states
    @State private var selectedSearchIndex: Int = 0
    @State private var searchText: String = ""
    @State private var sort: String = ""
    @State private var activeSheet: ActiveSheet? = nil
    @State private var selectedItem: StoreItem? = nil
    @State private var bidAskText: String = ""
    @State private var note: String = ""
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
        case .item:    return "Search items..."
        case .caravan: return "Search market..."
        case .crypto:  return "Search coins..."
        default:       return ""
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Pro")
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Spacer()
            }
            .padding(.top, normalizeHeight(6))

            HStack(alignment: .center) {
                ProTabs(selectedTab: $router.selectedTerminalTab)

                if router.selectedTerminalTab != .signal {
                    Button {
                        sortAscending.toggle()
                        if router.selectedTerminalTab == .caravan {
                            sort = sortAscending ? "asc" : "desc"
                        }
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
            .padding(.top, normalizeHeight(16))

            if router.selectedTerminalTab == .item {
                if marketplaceVM.isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(filteredPairs) { pair in
                                PairRowItem(pair: pair)
                            }
                        }
                        .padding(.top, normalizeHeight(12))
                        .padding(.bottom, normalizeHeight(16))
                    }
                }
            } else if router.selectedTerminalTab == .caravan {
                MerchantItems(
                    games: gamesVM.games,
                    selectedSearchIndex: $selectedSearchIndex,
                    searchText: $searchText,
                    sort: $sort,
                    selectedItem: $selectedItem
                )
                .onChange(of: selectedItem) { _, new in
                    if let item = new { activeSheet = .itemDetail(item: item) }
                }
                .sheet(item: $activeSheet, onDismiss: { selectedItem = nil }) { sheetType in
                    caravanSheetContent(for: sheetType)
                }
                .onReceive(storeItemsVM.$buyStoreError) { error in
                    if error != nil, let item = selectedItem {
                        activeSheet = .insufficientBalance(item: item)
                    }
                }
                .onReceive(storeItemsVM.$bidStoreError) { error in
                    if error != nil, let item = selectedItem {
                        activeSheet = .insufficientBalance(item: item)
                    }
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
        .padding(.horizontal, normalizeWidth(16))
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
                            .frame(width: normalizeWidth(22), height: normalizeWidth(22))
                            .foregroundStyle(.colorTextDark.opacity(0.4))
                            .padding(.vertical, normalizeHeight(10))
                            .padding(.horizontal, normalizeWidth(10))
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
            sort = ""
        }
        .onAppear {
            if marketplaceVM.pairs.isEmpty {
                marketplaceVM.getPairs()
            }
            if binanceVM.allTickers.isEmpty {
                binanceVM.fetchAllTickers()
            }
            storeItemsVM.gameId = gameIdForCaravan()
            storeItemsVM.loadFirstPage(forceRefresh: false)
            gamesVM.loadFirstPage(forceRefresh: false)
        }
    }

    private func gameIdForCaravan() -> String? {
        switch selectedSearchIndex {
        case 1: return "game-1"
        case 2: return "game-2"
        case 3: return "game-3"
        default: return nil
        }
    }

    @ViewBuilder
    private func caravanSheetContent(for sheetType: ActiveSheet) -> some View {
        switch sheetType {
        case .itemDetail(let item):
            if FirebaseAuthService.shared.currentUser?.uid == item.sellerId {
                DeleteItemSheet(
                    title: "Delete Listing?",
                    description: "This will remove your listing from the market.\n You can't undo this action.",
                    action: {
                        storeItemsVM.deleteStoreItem(id: item.id) {
                            activeSheet = nil
                            storeItemsVM.loadFirstPage(forceRefresh: true)
                            userVM.getUserItems(forceRefresh: true)
                        }
                    }
                )
            } else {
                NavigationStack {
                    BuyItemModal(
                        itemId: item.itemId,
                        bidAskText: $bidAskText,
                        imageUrl: item.imageUrl,
                        itemText: item.name,
                        itemPrice: item.price,
                        itemCurrency: item.currency,
                        description: item.description,
                        note: $note
                    ) {
                        if !bidAskText.isEmpty {
                            storeItemsVM.bidStoreItem(id: item.id, bid: bidAskText) {
                                activeSheet = nil
                                selectedItem = nil
                            }
                        } else {
                            storeItemsVM.buyStoreItem(id: item.id) {
                                activeSheet = nil
                                userVM.getUserWallet(forceRefresh: true)
                            }
                        }
                    }
                    .toolbar(.hidden, for: .navigationBar)
                }
            }
        case .insufficientBalance(let item):
            InsufficientBalanceSheet(
                itemPrice: item.price,
                yourBalance: userVM.wallet?.usdBalance ?? "Unknown",
                bidAskText: $bidAskText
            ) {
                if !bidAskText.isEmpty {
                    storeItemsVM.bidStoreItem(id: item.id, bid: bidAskText) {
                        activeSheet = nil
                    }
                }
            }
            .presentationDragIndicator(.visible)
            .onAppear { userVM.getUserWallet() }
        default:
            EmptyView()
        }
    }
}

#Preview {
    ProView()
}
