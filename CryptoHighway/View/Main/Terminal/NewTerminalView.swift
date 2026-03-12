import SwiftUI

struct NewTerminalView: View {
    // Global ViewModels
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel

    @StateObject private var vm = NewTerminalViewModel()
    @State private var priceInfoSheet = false

    var body: some View {
        applySheetListeners(
            to: applyDataListeners(
                to: applyInteractionListeners(to: rootLayout)
            )
        )
        .onAppear {
            setupView()
            vm.startTimer()
        }
        .onDisappear {
            vm.stopTimer()
            vm.reset()
            marketplaceVM.marketQuote = nil
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    var rootLayout: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                HeaderView(
                    selectedTab: .constant(1),
                    avatarUrl: authVM.user?.avatarUrl ?? "Unknown",
                    isHidden: true
                )

                TerminalTabs(selectedTab: $vm.selectedTab)
                    .padding(.top, normalizeHeight(8))
                    .padding(.horizontal, normalizeWidth(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        contentSection
                    }
                }

            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 0) {
                    actionButtonSection
                        .padding(.bottom, normalizeHeight(10))

                    TerminalNumpad(
                        input: $vm.numpadValue,
                        maxValue: vm.calculateMaxNumpadValue(
                            snapshot: marketplaceVM.pairSnapshot,
                            wallet: userVM.wallet
                        )
                    )
                    .padding(.horizontal, normalizeWidth(16))
                }
                .background(Color.colorTabBar)
                .safeAreaPadding(.bottom)
            }
        }
    }

    // MARK: - Modifier Helpers

    private func applyInteractionListeners<V: View>(to view: V) -> some View {
        view
            .onChange(of: vm.numpadValue) { _, _ in requestMarketQuote() }
            .onChange(of: vm.isBuyMode) { _, _ in handleModeOrSnapshotChange() }
            .onChange(of: vm.selectedTab) { _, _ in handleModeOrSnapshotChange()
            }
    }

    private func applyDataListeners<V: View>(to view: V) -> some View {
        view
            .onChange(of: marketplaceVM.pairSnapshot?.tradePairId) { _, _ in
                handleModeOrSnapshotChange()
            }
            .onChange(of: marketplaceVM.isBuyAnItemError) { _, val in
                handleError(val)
            }
            .onChange(of: marketplaceVM.isSellAnItemError) { _, val in
                handleError(val)
            }
            .onChange(of: marketplaceVM.pairs) { _, pairs in
                if !pairs.isEmpty, vm.selectedPair == nil {
                    if let restored = vm.restoreLastSelectedPair(
                        availablePairs: pairs
                    ) {
                        handlePairSelection(restored)
                    }
                }
            }
    }

    private func applySheetListeners<V: View>(to view: V) -> some View {
        view
            .sheet(isPresented: $vm.showSelectPairSheet) {
                SelectPairSheet { pair in handlePairSelection(pair) }
            }
            .sheet(isPresented: $vm.showSuccessSheet) {
                statusSheet(
                    image: "success-2",
                    text: vm.isBuyMode ? "Item bought!" : "Item sold!"
                )
            }
            .sheet(isPresented: $vm.showOrderSuccessSheet) {
                statusSheet(
                    image: "success-2",
                    text: "Order created successfully!"
                )
            }
            .sheet(isPresented: $vm.showErrorSheet) {
                statusSheet(image: "error", text: vm.errorText)
            }
            .sheet(
                isPresented: $priceInfoSheet,
                content: {
                    let info = vm.calculatePriceInfo(
                        pairSnapShot: marketplaceVM.pairSnapshot,
                        marketQuote: marketplaceVM.marketQuote
                    )
                    PriceInfoSheet(
                        rate: info.rate,
                        priceImpact: info.impact,
                        minReceived: info.minReceived
                    ) {
                        priceInfoSheet = false
                    }
                }
            )
            .fullScreenCover(isPresented: $vm.showPriceSheet) {
                priceSheetContent
            }
    }
}

// MARK: - Content Components
extension NewTerminalView {

    var contentSection: some View {
        Group {
            TerminalMerchantsCard(
                pair: vm.selectedPair,
                userItem: vm.isBuyMode ? vm.quoteUserItem : vm.baseUserItem,
                isBuyMode: vm.isBuyMode,
                action: {
                    hapticFeedback()
                    vm.showSelectPairSheet = true
                }
            )
            .padding(.top, normalizeHeight(8))
            .zIndex(0)

            TerminalValueCard(
                valueText: vm.numpadValue,
                baseImageUrl: vm.selectedPair?.baseItemImageUrl,
                estimatedText: estimatedTotalText,
                quoteUnit: getQuoteUnit(),
                isLoading: marketplaceVM.isGetMarketQuoteLoading
            )
            .padding(.top, 1)
            .zIndex(1)

            TerminalCashCard(
                isBuyMode: $vm.isBuyMode,
                pair: vm.selectedPair,
                userItem: vm.isBuyMode ? vm.baseUserItem : vm.quoteUserItem,
                valueText: vm.numpadValue,
                estimatedText: estimatedTotalText,
                isLoading: marketplaceVM.isGetMarketQuoteLoading
            )
            .padding(.top, normalizeHeight(4))
            .zIndex(1)

            TerminalCashCardInfo(
                pair: vm.selectedPair,
                snapshot: marketplaceVM.pairSnapshot,
                isBuyMode: vm.isBuyMode,
                isTimeTab: vm.selectedTab == .time,
                overridePriceText: vm.selectedTab == .time
                    ? vm.limitPriceText : nil,
                onTap: {
                    hapticFeedback()
                    if vm.selectedTab == .time {
                        vm.showPriceSheet = true
                    } else {
                        priceInfoSheet = true
                    }
                },
                isLoading: marketplaceVM.isGetPairSnapshotLoading,
                lastTimerTriggerDate: vm.lastTimerTriggerDate
            )
            .padding(.top, 1)
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    var actionButtonSection: some View {
        NewActionButton(
            name: vm.isBuyMode ? "Buy" : "Sell",
            backgroundColor: vm.isBuyMode
                ? Color(hex: "#00FFE6") : .colorPrimary2,
            isLoading: vm.isTrading,
            action: {
                vm.validateAndExecuteTrade(
                    marketplaceVM: marketplaceVM,
                    userVM: userVM
                ) {
                    if let current = vm.selectedPair {
                        handlePairSelection(current)
                    }
                    requestMarketQuote()
                }
            }
        )
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - Computed & Helpers for UI

    private var priceSheetContent: some View {
        let rawBase = vm.getInitialPriceForLimit(
            snapshot: marketplaceVM.pairSnapshot
        )
        let initial = rawBase.filter { $0.isNumber || $0 == "." || $0 == "," }

        let triggerTitle = "Trigger when"

        let baseImg =
            vm.baseUserItem?.imageUrl ?? vm.selectedPair?.baseItemImageUrl
        let quoteImg =
            vm.quoteUserItem?.imageUrl ?? vm.selectedPair?.quoteItemImageUrl

        return PriceSheet(
            isBuyMode: vm.isBuyMode,
            triggerTitle: triggerTitle,
            quoteAssetName: getQuoteUnit(),
            currentPrice: rawBase,
            initialPrice: initial,
            baseImageUrl: baseImg,
            quoteImageUrl: quoteImg,
            onConfirm: { newPrice, expiresAt in
                vm.limitPriceText = newPrice
                vm.limitExpiresAt = expiresAt
            }
        )
    }

    private func getQuoteUnit() -> String {
        guard let pair = vm.selectedPair else { return "USD" }
        return pair.quoteAsset == "USD"
            ? "USD" : (pair.quoteItemName ?? pair.quoteAsset)
    }

    private var estimatedTotalText: String? {
        guard let qty = Int(vm.numpadValue), qty > 0 else { return nil }
        guard let quote = marketplaceVM.marketQuote,
            quote.tradePairId == vm.selectedPair?.id
        else { return nil }
        return quote.estimatedTotal
    }

    private func statusSheet(image: String, text: String) -> some View {
        Image_TextSheet(imageName: image, text: text)
            .presentationDetents([.height(200)])
            .presentationDragIndicator(.visible)
            .onDisappear {
                vm.numpadValue = "0"
                marketplaceVM.marketQuote = nil
                marketplaceVM.pairSnapshot = nil
                if let pair = vm.selectedPair {
                    marketplaceVM.getPairSnapshot(pairId: pair.id)
                }
            }
    }
}

// MARK: - Logic & Actions
extension NewTerminalView {

    private func setupView() {
        userVM.getUserWallet(forceRefresh: true) {
            if marketplaceVM.pairs.isEmpty { marketplaceVM.getPairs() }

            vm.onRefresh = {
                if let pair = vm.selectedPair {
                    marketplaceVM.getPairSnapshot(pairId: pair.id)
                    requestMarketQuote()
                }
            }
        }

        if let pair = vm.selectedPair {
            userVM.fetchSingleItem(itemId: pair.baseItemId)
                .receive(on: DispatchQueue.main)
                .sink { vm.baseUserItem = $0 }
                .store(in: &vm.cancellables)

            if pair.quoteAsset != "USD", let quoteId = pair.quoteItemId {
                userVM.fetchSingleItem(itemId: quoteId)
                    .receive(on: DispatchQueue.main)
                    .sink { vm.quoteUserItem = $0 }
                    .store(in: &vm.cancellables)
            }
        }

        if !marketplaceVM.pairs.isEmpty, vm.selectedPair == nil {
            if let restored = vm.restoreLastSelectedPair(
                availablePairs: marketplaceVM.pairs
            ) {
                handlePairSelection(restored)
            }
        }

        if marketplaceVM.pairs.isEmpty {
            marketplaceVM.getPairs()
        }
    }

    private func handleModeOrSnapshotChange() {
        vm.clampNumpad(
            snapshot: marketplaceVM.pairSnapshot,
            wallet: userVM.wallet
        )
        requestMarketQuote()
    }

    private func handleError(_ msg: String?) {
        vm.isTrading = false
        if let msg = msg {
            vm.errorText = msg
            vm.showErrorSheet = true
        }
    }

    private func handlePairSelection(_ pair: PairData) {
        vm.handlePairSelection(pair)
        marketplaceVM.marketQuote = nil
        vm.cancellables.removeAll()

        marketplaceVM.getPairSnapshot(pairId: pair.id)

        // Item fetch logic (Bu kısım userVM içinde bir metoda da taşınabilir)
        userVM.fetchSingleItem(itemId: pair.baseItemId)
            .receive(on: DispatchQueue.main)
            .sink { vm.baseUserItem = $0 }
            .store(in: &vm.cancellables)

        if pair.quoteAsset != "USD", let quoteId = pair.quoteItemId {
            userVM.fetchSingleItem(itemId: quoteId)
                .receive(on: DispatchQueue.main)
                .sink { vm.quoteUserItem = $0 }
                .store(in: &vm.cancellables)
        }
    }

    private func requestMarketQuote() {
        guard let pair = vm.selectedPair, let qty = Int(vm.numpadValue), qty > 0
        else {
            if (Int(vm.numpadValue) ?? 0) <= 0 {
                marketplaceVM.marketQuote = nil
            }
            return
        }

        marketplaceVM.getMarketQuote(
            tradePairId: pair.id,
            side: vm.isBuyMode ? "BUY" : "SELL",
            quantity: String(qty)
        )
    }

}

#Preview {
    ZStack(alignment: .bottom) {
        NewTerminalView()
            .environmentObject(UserViewModel())
            .environmentObject(RealTimeViewModel())
            .environmentObject(MarketPlaceViewModel())
            .environmentObject(AuthViewModel())

        NewCustomTabBar(selectedTab: .constant(.main), activePage: .terminal) {
            //
        } onTapMain: {
            //
        } onTapPro: {
            //
        }
    }

}
