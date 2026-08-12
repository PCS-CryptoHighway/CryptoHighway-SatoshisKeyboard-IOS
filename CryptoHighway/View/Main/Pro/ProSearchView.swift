import SwiftUI

struct ProSearchView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var gamesVM: GamesViewModel
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var userVM: UserViewModel

    @State private var searchText = ""
    @State private var selectedItem: StoreItem? = nil
    @State private var activeSheet: ActiveSheet? = nil
    @State private var bidAskText: String = ""
    @State private var note: String = ""

    private var filteredPairs: [PairData] {
        let sorted = marketplaceVM.pairs.sorted {
            (Double($0.volume24h) ?? 0) > (Double($1.volume24h) ?? 0)
        }
        guard !searchText.isEmpty else { return sorted }
        return sorted.filter {
            $0.baseItemName.localizedCaseInsensitiveContains(searchText) ||
            $0.quoteAsset.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredTickers: [Ticker24h] {
        guard !searchText.isEmpty else { return marketVM.allTickers }
        return marketVM.allTickers.filter {
            $0.symbol.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var prompt: String {
        switch router.selectedTerminalTab {
        case .item:    return "Search items..."
        case .store:   return "Search market..."
        case .signal:  return "Search coins..."
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: normalizeHeight(8)) {
                switch router.selectedTerminalTab {
                case .item:
                    ForEach(filteredPairs) { pair in
                        PairRowItem(pair: pair)
                    }
                case .store:
                    MerchantItems(
                        games: gamesVM.games,
                        selectedSearchIndex: .constant(0),
                        searchText: $searchText,
                        sort: .constant(""),
                        selectedItem: $selectedItem
                    )
                    .onChange(of: selectedItem) { _, new in
                        if let item = new { activeSheet = .itemDetail(item: item) }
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
                case .signal:
                    ForEach(filteredTickers, id: \.symbol) { ticker in
                        CryptoTickerRow(ticker: ticker)
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(16))
        }
        .background(DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")))
        .searchable(text: $searchText, placement: .automatic, prompt: prompt)
        .sheet(item: $activeSheet, onDismiss: { selectedItem = nil }) { sheetType in
            sheetContent(for: sheetType)
        }
    }

    @ViewBuilder
    private func sheetContent(for sheetType: ActiveSheet) -> some View {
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
                        itemCode: item.itemCode,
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
            // İŞLEV #6 — currency-aware künye (TerminalCaravanView T7 aynası):
            // fiyat kendi para birimiyle; bakiye USD ilanında cüzdan USD'si,
            // item-currency (GOLD vb.) ilanında o item'ın gerçek adedi.
            // PARA İŞARETİ (P1XSymbol.swift) — künyedeki BİRİM adı; backend
            // kodu "USD" ama oyuncunun cüzdanı P1X.
            let purseText: String = item.currency == "USD"
                ? "\(formattedPrice(userVM.wallet?.usdBalance ?? "0")) \(P1XSymbol.code)"
                : "\(userVM.userItems.first(where: { $0.itemCode == item.currency })?.availableQuantity ?? 0) \(item.currency)"
            // SAYI POLİTİKASI §7b.2 FACT-4 (maliyet) + FACT-8 (yetersiz bakiye
            // uyarısı) — TerminalCaravanView ile aynı kural, aynı fix.
            InsufficientBalanceSheet(
                itemPrice: "\(TrueScale.exactAmount(item.price)) \(P1XSymbol.displayCode(item.currency))",
                yourBalance: purseText,
                bidAskText: $bidAskText,
                action: {
                    if !bidAskText.isEmpty {
                        storeItemsVM.bidStoreItem(id: item.id, bid: bidAskText) {
                            activeSheet = nil
                        }
                    }
                },
                addFunds: {
                    activeSheet = nil
                    if item.currency == "USD" {
                        router.pushLFA()
                    } else {
                        router.pushPurchase(tab: .gold)
                    }
                },
                ctaTitle: item.currency == "USD"
                    ? AppLocale.t("insufficient.cta.earnP1X")
                    : AppLocale.t("insufficient.cta.getGold")
            )
            .presentationDragIndicator(.visible)
            .onAppear { userVM.getUserWallet() }
        default:
            EmptyView()
        }
    }
}
