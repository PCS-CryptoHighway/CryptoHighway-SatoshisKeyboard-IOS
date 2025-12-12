//
//  Market.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct Market: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var binanceVM: BinanceViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var orderVM: OrderViewModel
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var favoritesVM: FavoritesViewModel
    @EnvironmentObject var symbolSearchVM: SymbolSearchViewModel
    @EnvironmentObject var pricesVM: PricesViewModel

    @State private var showCreateErrorSheet: Bool = false
    @State private var selectedSymbol: String = "BTC"
    @State private var selectedTime: String = "1s"
    @State private var value: Double = 1
    @State private var coinValue: Double = 1
    @State private var selection: Int = 1
    @State private var orderSelection: Int = 0
    @State private var searchFavorite: Bool = false
    @State private var searchText: String = ""
    @State private var searchSelection: Int = 0
    @State private var showIntervals: Bool = false
    @State private var selectedIntervals: Set<String> = [
        "1s", "1m", "3m", "5m", "30m", "1h",
    ]
    @State private var orderPlacedSheet: Bool = false
    @State private var limitInput: String = ""
    @State private var marginUsdInput: String = ""
    @State private var selectionDebounceTask: Task<Void, Never>?
    @State private var showHarvestInfo: Bool = false

    @FocusState private var isLimitFocused: Bool
    @FocusState private var isCoinFocused: Bool

    @StateObject private var keyboard = KeyboardObserver()

    @State private var attackType: AttackType = .bull
    @State private var currentLeverage = 100
    @State private var attackTriggerID: UUID? = nil
    
    @State private var timeMachineAnimation: Bool = false

    private func toBackend(_ s: String) -> String {
        let up = s.uppercased()
        return up.hasSuffix("USDT") ? up : up + "USDT"
    }

    var pageName: String = "Market"
    let onOpenSilkroad: () -> Void

    init(pageName: String = "Market", onOpenSilkroad: @escaping () -> Void = {})
    {
        self.pageName = pageName
        self.onOpenSilkroad = onOpenSilkroad
    }

    var body: some View {
        ZStack {
            Color.colorBackgroundDark
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Header(pageName: "Market") {
                    router.pushProfile(from: .crypto)
                }

                ScoreHeading()

                ScrollViewReader { proxy in
                    mainScrollView(proxy: proxy)
                }

                fixedBottomControls
            }
            .onChange(of: orderSelection) {
                handleOrderSelectionChange(sel: orderSelection)
            }

            // Attack Overlay Logic
            MarketAttackOverlay(
                triggerID: attackTriggerID,
                type: attackType,
                leverage: Int(value)
            )
            .zIndex(999)
            
            if timeMachineAnimation{
                TimeMachineAnimation {
                    timeMachineAnimation = false
                }
            }

        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .onTapGesture { hideKeyboard() }
        .onAppear(perform: handleOnAppear)
        .onDisappear(perform: handleOnDisappear)
        .onChange(of: favoritesVM.favorites.map(\.coin)) { _, newCoins in
            handleFavoritesChange(coins: newCoins)
        }
        .onChange(of: selectedSymbol) { _, sym in
            pricesVM.startTracking(symbols: ["\(sym)USDT"])
        }
        .sheet(isPresented: $searchFavorite) {
            SearchAndFavoritesSheet(
                searchSelection: $searchSelection,
                searchText: $searchText
            )
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showIntervals) {
            IntervalsSheet(selected: $selectedIntervals)
                .presentationDragIndicator(.visible)
        }
        .sheet(
            isPresented: $orderPlacedSheet,
            onDismiss: { orderPlacedSheet = false }
        ) {
            Image_TextSheet(
                imageName: "success-2",
                text: "Order Placed!\n You can view it in Open Orders."
            )
            .presentationDetents([.height(normalizeHeight(212))])
            .presentationDragIndicator(.visible)
        }
        .sheet(
            item: $orderVM.createError
        ) { error in
            let content = errorContent(for: error)
            DeleteItemSheet(
                title: content.title,
                description: content.description,
                actionButtonName: content.buttonTitle,
                action: {
                    orderVM.createError = nil
                    content.action()
                }
            )
        }
        .sheet(
            isPresented: $showHarvestInfo,
            onDismiss: {
                showHarvestInfo = false
                timeMachineAnimation = false
            },
            content: {
                harvestInfoContent
            }
        )

    }

    // MARK: - Subviews
    private func mainScrollView(proxy: ScrollViewProxy) -> some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                Color.clear.frame(height: 1).id("top")

                TimeButtons(
                    intervals: $selectedIntervals,
                    selectedTime: $selectedTime,
                    moreAction: { showIntervals = true }
                )
                .padding(.leading, normalizeWidth(16))
                .padding(.top, normalizeHeight(30))

                FavoritesCoinsAndSearch(
                    selectedSymbol: $selectedSymbol,
                    action: { searchFavorite = true },
                )
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(7))

                Group {
                    if binanceVM.isLoading && binanceVM.candles.isEmpty {
                        ZStack {
                            Color.clear.frame(height: normalizeHeight(250))
                            ProgressView()
                                .tint(.colorPrimary1)
                        }
                    } else if !binanceVM.candles.isEmpty {
                        PriceLineChart(
                            symbol: "\(selectedSymbol)USDT",
                            interval: selectedTime,
                            backfillLimit: 100
                        )
                        .frame(height: normalizeHeight(250))

                    } else {
                        ChartErrorView(
                            message: binanceVM.lastError
                                ?? "Connection Error",
                            onRetry: {
                                binanceVM.stop()
                                Task {
                                    try? await Task.sleep(
                                        nanoseconds: 200_000_000
                                    )
                                    binanceVM.start(
                                        symbol: "\(selectedSymbol)USDT",
                                        interval: selectedTime,
                                        backfillLimit: 100,
                                        forceRefresh: true
                                    )
                                }
                            }
                        )
                        .frame(height: normalizeHeight(250))
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(7))

                Section(header: stickyHeader) {
                    listContent
                    Spacer()
                }
            }
        }
        .refreshable {
            await handlePullToRefresh()
        }
        .onChange(of: orderSelection) {
            withAnimation {
                proxy.scrollTo("top", anchor: .top)
            }
        }
    }

    // MARK: - Fixed Bottom Area
    @ViewBuilder
    private var fixedBottomControls: some View {
        VStack(spacing: 0) {
            CoinAction(
                text: selectedSymbol,
                pnl: formattedPnl(binanceVM.dayChangePct),
                current: formattedPrice(binanceVM.lastPrice)
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))

            ActionButton(
                shortAction: createShortOrder,
                action: handleAction,
                longAction: createLongOrder
            )
            .disabled(orderVM.isLoadingCreate)
            .padding(.top, normalizeHeight(12))

            LeverageLimitMarket(
                value: $value,
                limitInput: $limitInput,
                selection: $selection,
                marginUsdInput: $marginUsdInput,
                coinValue: $coinValue
            )
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(20))

        }
        .background(Color.colorBackgroundDark)
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: max(0, keyboard.height))
        }
    }

    // Liste İçeriği
    @ViewBuilder
    private var listContent: some View {
        if positionsVM.isClosingAllPositions {
            ProgressView()
                .tint(.colorPrimary1)
                .padding()
        } else {
            // View Identity'yi korumak için Group içine alabiliriz
            Group {
                switch orderSelection {
                case 0: PositionsList(mode: "MARKET")
                case 1: OrdersList(mode: "MARKET")
                default: TradesList(mode: "MARKET")
                }
            }
            // Bu listelerin minimum bir yüksekliği olduğundan emin olun
            .frame(minHeight: 300, alignment: .top)
        }
    }

    // Yapışkan Başlık (Header)
    private var stickyHeader: some View {
        HStack {
            UnderlineSegmentedPicker(
                selection: $orderSelection,
                items: ["Positions", "Orders", "Trades"]
            )

            closeButton(side: "SHORT", text: "Close\n Bear")
            closeButton(side: "LONG", text: "Close\n Bull")
            closeButton(side: nil, text: "Close\n All")
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(16))
        .background(Color.colorBackgroundDark)
    }

    // Close Button Helper
    private func closeButton(side: String?, text: String) -> some View {
        CloseBearBullButton(
            action: {
                if let side = side {
                    positionsVM.closeAllPositions(side: side) {
                        handleCloseAllButton()
                    }
                } else {
                    positionsVM.closeAllPositions { handleCloseAllButton() }
                }
            },
            text: text
        )
        .disabled(positionsVM.openPositions.isEmpty)
        .opacity(positionsVM.openPositions.isEmpty ? 0.2 : 1.0)
    }

    //Harvest Sheet
    @ViewBuilder
    private var harvestInfoContent: some View {
        if positionsVM.harvestPreviewData?.harvested == 0 {
            InfoCloseSheet {
                showHarvestInfo = false
                timeMachineAnimation = false
            }
        } else {
            DeleteItemSheet(
                title: "Harvest Profits",
                description:
                    "Harvest \(positionsVM.harvestPreviewData?.harvested ?? 0) positions for \(formatToShortNumber((positionsVM.harvestPreviewData?.totalProfitUsd ?? "0"))) profit. Fee: \(positionsVM.harvestPreviewData?.fee.GOLD ?? 0). Proceed?",
                actionButtonName: "Confirm"
            ) {
                positionsVM.postHarvestProfits {
                    showHarvestInfo = false
                    timeMachineAnimation = false
                    positionsVM.refreshPositions(forceRefresh: true)
                    userVM.getUserWallet(forceRefresh: true)
                }
            }
        }
    }
}

// MARK: - Logic & Extensions
extension Market {

    // Action Button Logic - Short
    private func createShortOrder() {
        attackType = .bear
        currentLeverage = Int(value)
        attackTriggerID = UUID()

        orderVM.createOrder(
            symbol: "\(selectedSymbol)USDT",
            side: "SHORT",
            type: selection == 0 ? "LIMIT" : "MARKET",
            mode: "MARKET",
            marginUsd: "\(coinValue)",
            price: selection == 0 ? payloadString(from: limitInput) : nil,
            leverage: Int(value)
        ) {
            handleOrderSuccess()
        }
    }

    // Action Button Logic - Long
    private func createLongOrder() {
        attackType = .bull
        currentLeverage = Int(value)
        attackTriggerID = UUID()

        orderVM.createOrder(
            symbol: "\(selectedSymbol)USDT",
            side: "LONG",
            type: selection == 0 ? "LIMIT" : "MARKET",
            mode: "MARKET",
            marginUsd: "\(Int(coinValue))",
            price: selection == 0 ? payloadString(from: limitInput) : nil,
            leverage: Int(value)
        ) {
            handleOrderSuccess()
        }
    }

    private func handleAction() {
        positionsVM.getHarvestProfitsPreview {
            timeMachineAnimation = true
            showHarvestInfo = true
        }
    }

    // Lifecycle Handlers
    private func handleOnAppear() {
        if positionsVM.openPositions.isEmpty {
            positionsVM.refreshPositions(targetStatus: "OPEN", mode: "MARKET")
        }
        favoritesVM.refreshFavorites()

        // DÜZELTME 5: Task'leri biraz daha kontrollü başlatalım
        Task {
            // Main thread'i hemen bloklamaması için yield veya sleep
            try? await Task.sleep(nanoseconds: 500_000_000)

            await MainActor.run {
                positionsVM.refreshPositions(
                    targetStatus: "CLOSED",
                    mode: "MARKET"
                )

                if orderVM.orders.isEmpty {
                    orderVM.refreshOrders(
                        targetStatus: "PENDING",
                        mode: "MARKET"
                    )
                }

                // Favoriler ve takip logic'i
                let favoritesSymbols = favoritesVM.favorites.map {
                    toBackend($0.coin)
                }
                var allSymbols = Set(favoritesSymbols)
                allSymbols.insert("\(selectedSymbol)USDT")
                pricesVM.startTracking(symbols: allSymbols)
            }
        }
    }

    private func handleOnDisappear() {
        isLimitFocused = false
        isCoinFocused = false
        orderPlacedSheet = false
        showIntervals = false
        searchFavorite = false

        Task.detached {
            RealTimeCenter.shared.service.updatePnlPositions([])
        }
    }

    private func handleOrderSelectionChange(sel: Int) {
        Task { @MainActor in
            selectionDebounceTask?.cancel()
            selectionDebounceTask = Task { @MainActor in
                try? await Task.sleep(nanoseconds: 200_000_000)
                guard !Task.isCancelled else { return }
                handleTabSelection(sel)
            }
        }
    }

    private func handleFavoritesChange(coins: [String]) {
        let set = Set(coins.map(toBackend))
        if !set.isEmpty {
            pricesVM.startTracking(symbols: set)
        }
    }

    //MARK: Clear All
    private func clearAll() {
        limitInput = ""
        marginUsdInput = ""
        coinValue = 1
        value = 1
        selection = 1
        isCoinFocused = false
        isLimitFocused = false
    }

    //MARK: Handle Order Success
    private func handleOrderSuccess() {
        clearAll()

        Task {
            userVM.getUserWallet(forceRefresh: true)

            orderVM.refreshOrders(
                targetStatus: "PENDING",
                mode: "MARKET",
                forceRefresh: true
            )
            positionsVM.refreshPositions(
                targetStatus: "OPEN",
                mode: "MARKET",
                forceRefresh: true
            )
        }
    }

    //MARK: Handle Tab Selection
    private func handleTabSelection(_ selection: Int) {
        switch selection {
        case 0:
            positionsVM.refreshPositions(targetStatus: "OPEN", mode: "MARKET")
        case 1: orderVM.refreshOrders(targetStatus: "PENDING", mode: "MARKET")
        case 2:
            positionsVM.refreshPositions(targetStatus: "CLOSED", mode: "MARKET")
        default: break
        }
    }

    private func handleCloseAllButton() {
        positionsVM.refreshPositions(
            targetStatus: "OPEN",
            mode: "MARKET",
            forceRefresh: true
        )
        positionsVM.refreshPositions(
            targetStatus: "CLOSED",
            mode: "MARKET",
            forceRefresh: true
        )
        orderVM.refreshOrders(
            targetStatus: "PENDING",
            mode: "MARKET",
            forceRefresh: true
        )
    }

    private func handlePullToRefresh() async {
        await Task.detached(priority: .userInitiated) {
            await MainActor.run {
                userVM.getUserWallet(forceRefresh: true)
                favoritesVM.refreshFavorites(forceRefresh: true)

                switch orderSelection {
                case 0:
                    positionsVM.refreshPositions(
                        targetStatus: "OPEN",
                        mode: "MARKET",
                        forceRefresh: true
                    )
                case 1:
                    orderVM.refreshOrders(
                        targetStatus: "PENDING",
                        mode: "MARKET",
                        forceRefresh: true
                    )
                case 2:
                    positionsVM.refreshPositions(
                        targetStatus: "CLOSED",
                        mode: "MARKET",
                        forceRefresh: true
                    )
                default:
                    break
                }

                let trackingSymbol = toBackend(selectedSymbol)
                pricesVM.startTracking(symbols: [trackingSymbol])
            }
        }.value

        try? await Task.sleep(nanoseconds: 500_000_000)
    }

    private func errorContent(for error: AppError) -> (
        title: String, description: String, buttonTitle: String,
        action: () -> Void
    ) {
        switch error.code {

        case .insufficientGold:
            let currentLeverage = Int(value)
            let requiredGold = currentLeverage / 100
            let currentGold = userVM.wallet?.goldBalance ?? "0"

            return (
                title: "Insufficient Funds",
                description:
                    "You need \(requiredGold) GOLD to execute this action, you have \(currentGold) GOLD.",
                buttonTitle: "Buy GOLD",
                action: {
                    onOpenSilkroad()
                }
            )

        case .insufficientUSD:
            let currentUSD = userVM.wallet?.usdBalance ?? "0"

            return (
                title: "Insufficient Funds",
                description:
                    "Insufficient USD balance to open this position. You have \(currentUSD) USD.",
                buttonTitle: "Deposit USD",
                action: {
                    onOpenSilkroad()
                }
            )

        default:
            return (
                title: "Error",
                description: error.localizedMessage,
                buttonTitle: "OK",
                action: {
                }
            )
        }
    }
}

#Preview {
    Market()
        .environmentObject(UserViewModel())
        .environmentObject(OrderViewModel())
        .environmentObject(BinanceViewModel())
        .environmentObject(PositionsViewModel())
        .environmentObject(FavoritesViewModel())
        .environmentObject(SymbolSearchViewModel())
        .environmentObject(PricesViewModel())
        .environmentObject(SignalViewModel())
}
