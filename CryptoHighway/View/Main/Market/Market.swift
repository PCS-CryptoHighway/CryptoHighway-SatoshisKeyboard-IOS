//
//  Market.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct Market: View {
    @StateObject private var vm = MarketScreenViewModel()
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var userVM: UserViewModel
    @StateObject private var orderVM = OrderViewModel()
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var favoritesVM: FavoritesViewModel
    @EnvironmentObject var symbolSearchVM: SymbolSearchViewModel
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel

    @State private var hasAppeared: Bool = false
    @FocusState private var isLimitFocused: Bool
    @FocusState private var isCoinFocused: Bool

    @StateObject private var keyboard = KeyboardObserver()

    var pageName: String = "CryptoMarket"
    let onOpenTerminal: () -> Void

    init(pageName: String = "CryptoMarket", onOpenSilkroad: @escaping () -> Void = {})
    {
        self.pageName = pageName
        self.onOpenTerminal = onOpenSilkroad
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorTabBar
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Header(pageName: "CryptoMarket") {
                        router.pushProfile(context: .terminal)
                    }

                    ScoreHeading()

                    ScrollViewReader { proxy in
                        mainScrollView(proxy: proxy)
                    }
                    .frame(maxHeight: .infinity)

                    MarketBottomControls(
                        selectedSymbol: vm.selectedSymbol,
                        pnl: formattedPnl(marketVM.dayChangePct),
                        currentPrice: formattedPrice(marketVM.lastPrice),
                        value: $vm.value,
                        limitInput: $vm.limitInput,
                        selection: $vm.selection,
                        marginUsdInput: $vm.marginUsdInput,
                        coinValue: $vm.coinValue,
                        onCreateShort: createShortOrder,
                        onCreateLong: createLongOrder,
                        onHarvestAction: handleHarvestAction,
                        isLoading: orderVM.isLoadingCreate,
                        onLeverageInteraction: {
                            vm.checkLeverageWarning()
                        }
                    )
                    .layoutPriority(1)
                    .padding(.bottom, keyboard.height > 0 ? keyboard.height : normalizeHeight(82))
                    .animation(.easeOut(duration: 0.25), value: keyboard.height)
                }
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .onChange(of: vm.orderSelection) { _, newSel in
                    vm.handleTabChange(
                        to: newSel,
                        positionsVM: positionsVM,
                        orderVM: orderVM
                    )
                }

                // Attack Overlay Logic
                MarketAttackOverlay(
                    triggerID: vm.attackTriggerID,
                    type: vm.attackType,
                    leverage: Int(vm.value)
                )
                .zIndex(999)

                if vm.timeMachineAnimation {
                    TimeMachineAnimation {
                        vm.timeMachineAnimation = false
                    }
                }

            }
            .toolbar(.hidden, for: .navigationBar)
            .ignoresSafeArea(edges: .bottom)
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .onTapGesture { hideKeyboard() }
            .listenToLiveEquity(using: userVM)
            .onAppear(perform: handleOnAppear)
            .onDisappear(perform: handleOnDisappear)
            .sheet(isPresented: $vm.searchFavorite) {
                SearchAndFavoritesSheet(
                    searchSelection: $vm.searchSelection,
                    searchText: $vm.searchText
                )
                .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $vm.showIntervals) {
                IntervalsSheet(selected: $vm.selectedIntervals)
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
                isPresented: $vm.showHarvestInfo,
                onDismiss: {
                    vm.showHarvestInfo = false
                    vm.timeMachineAnimation = false
                },
                content: {
                    harvestInfoContent
                }
            )
            .sheet(isPresented: $vm.showLeverageWarning) {
                LeverageWarningSheet {
                    vm.showLeverageWarning = false
                }
            }
        }
    }

    // MARK: - Subviews
    private func mainScrollView(proxy: ScrollViewProxy) -> some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                Color.clear.frame(height: 1).id("top")

                TimeButtons(
                    intervals: $vm.selectedIntervals,
                    selectedTime: $vm.selectedTime,
                    moreAction: { vm.showIntervals = true }
                )
                .padding(.leading, normalizeWidth(16))
                .padding(.top, normalizeHeight(30))

                FavoritesCoinsAndSearch(
                    selectedSymbol: $vm.selectedSymbol,
                    action: { vm.searchFavorite = true },
                )
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(7))

                MarketChartSection(
                    selectedSymbol: vm.selectedSymbol,
                    selectedTime: vm.selectedTime
                )
                .padding(.bottom, normalizeHeight(0.5))

                // Plan §60 PASS 6 — Reusable inline disclaimer footer
                TradingDisclaimerFooter()

                Section(header: stickyHeader) {
                    listContent
                    Spacer()
                }
            }
        }
        .refreshable {
            await handlePullToRefresh()
        }
        .onChange(of: vm.orderSelection) {
            withAnimation {
                proxy.scrollTo("top", anchor: .top)
            }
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
                switch vm.orderSelection {
                case 0: PositionsList(mode: "MARKET")
                case 1: OrdersList(mode: "MARKET")
                default: TradesList(mode: "MARKET")
                }
            }
        }
    }

    // Yapışkan Başlık (Header)
    private var stickyHeader: some View {
        HStack {
            UnderlineSegmentedPicker(
                selection: $vm.orderSelection,
                items: ["Positions", "Orders", "Trades"]
            )

            // Plan §57 PASS 2 ROLLBACK — backend deploy olmadan request body
            // legacy ATTACK/REINFORCE. UI text "Short/Long" Apple-safe görünür.
            closeButton(side: "REINFORCE", text: "Close\n Short")
            closeButton(side: "ATTACK", text: "Close\n Long")
            closeButton(side: nil, text: "Close\n All")
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(16))
        .background(Color.colorTabBar)
    }

    // Close Button Helper
    private func closeButton(side: String?, text: String) -> some View {
        CloseBearBullButton(
            action: {
                let positions = side != nil
                    ? positionsVM.openPositions.filter { $0.side == side }
                    : positionsVM.openPositions
                let totalPnl = positions.compactMap { Double($0.pnlUsd) }.reduce(0, +)
                let totalMargin = positions.compactMap { Double($0.marginUsd) }.reduce(0, +)
                let pct = totalMargin > 0 ? (totalPnl / totalMargin) * 100 : 0
                let postPnl = {
                    NotificationCenter.default.post(
                        name: .positionClosed,
                        object: PnLClosePayload(
                            pnlUsd: totalPnl,
                            pnlPercent: pct,
                            symbol: "ALL",
                            side: side ?? "REALIZE"
                        )
                    )
                }
                if let side = side {
                    positionsVM.closeAllPositions(side: side) {
                        handleCloseAllButton()
                        postPnl()
                    }
                } else {
                    positionsVM.closeAllPositions {
                        handleCloseAllButton()
                        postPnl()
                    }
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
                vm.showHarvestInfo = false
                vm.timeMachineAnimation = false
            }
        } else {
            DeleteItemSheet(
                title: "Harvest Gains",
                description:
                    "Harvest \(positionsVM.harvestPreviewData?.harvested ?? 0) positions for \(formatToShortNumber((positionsVM.harvestPreviewData?.totalProfitUsd ?? "0"))) P1X earned. Fee: \(positionsVM.harvestPreviewData?.fee.GOLD ?? 0). Proceed?",
                actionButtonName: "Confirm"
            ) {
                positionsVM.postHarvestProfits {
                    vm.showHarvestInfo = false
                    vm.timeMachineAnimation = false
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
    // Plan §57 PASS 2 ROLLBACK — request body legacy REINFORCE (backend deploy
    // olmadan z.nativeEnum sadece eski enum kabul eder). UI label "Short"
    // korunur. Backend deploy olunca preprocess SHORT→REINFORCE otomatik.
    private func createShortOrder() {
        vm.createOrder(side: "REINFORCE", orderVM: orderVM) {
            userVM.getUserWallet(forceRefresh: true)
            positionsVM.refreshPositions(
                targetStatus: "OPEN",
                mode: "MARKET",
                forceRefresh: true
            )
        }
    }

    // Action Button Logic - Long
    // Plan §57 PASS 2 ROLLBACK — request body legacy ATTACK (yukardaki not)
    private func createLongOrder() {
        vm.createOrder(side: "ATTACK", orderVM: orderVM) {
            userVM.getUserWallet(forceRefresh: true)
            positionsVM.refreshPositions(
                targetStatus: "OPEN",
                mode: "MARKET",
                forceRefresh: true
            )
        }
    }

    private func handleHarvestAction() {
        positionsVM.getHarvestProfitsPreview {
            vm.timeMachineAnimation = true
            vm.showHarvestInfo = true
        }
    }

    // Lifecycle Handlers
    private func handleOnAppear() {
        guard !hasAppeared else { return }
        hasAppeared = true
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
                    vm.toBackend($0.coin)
                }
                var allSymbols = Set(favoritesSymbols)
                allSymbols.insert("\(vm.selectedSymbol)USDT")
            }
        }
    }

    private func handleOnDisappear() {
        hasAppeared = false
        isLimitFocused = false
        isCoinFocused = false
        vm.showIntervals = false
        vm.searchFavorite = false

        Task.detached {
            RealTimeCenter.shared.service.updatePnlPositions([])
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

                vm.performRefreshForTab(
                    vm.orderSelection,
                    positionsVM: positionsVM,
                    orderVM: orderVM,
                    force: true
                )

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
            let currentLeverage = Int(vm.value)
            let requiredGold = currentLeverage / 100
            let currentGold = userVM.goldItem?.availableQuantity ?? 0

            return (
                title: "Insufficient Funds",
                description:
                    "You need \(requiredGold) GOLD to execute this action, you have \(currentGold) GOLD.",
                buttonTitle: "Buy GOLD",
                action: {
                    onOpenTerminal()
                }
            )

        case .insufficientUSD:
            let currentUSD = userVM.wallet?.usdBalance ?? "0"

            return (
                title: "Insufficient Funds",
                description:
                    "Insufficient balance to open this position. You have $\(currentUSD).",
                buttonTitle: "Top Up",
                action: {
                    onOpenTerminal()
                }
            )

        case .keyboardRequired:
            return (
                title: "Keyboard Required",
                description:
                    "You need to equip a Keyboard to the Crypto slot to open a trade.",
                buttonTitle: "Go to Activity",
                action: {
                    router.selectedBottomTab = .activity
                    router.activeTab = .activity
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
        
        .environmentObject(MarketViewModel())
        .environmentObject(PositionsViewModel())
        .environmentObject(FavoritesViewModel())
        .environmentObject(SymbolSearchViewModel())
        .environmentObject(SignalViewModel())
}
