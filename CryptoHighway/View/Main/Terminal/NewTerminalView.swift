import SwiftUI

struct NewTerminalView: View {
    // Global ViewModels
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @EnvironmentObject var userVM: UserViewModel
    
    // Local View State (Yeni oluşturduğumuz sınıf)
    @StateObject private var vm = NewTerminalViewModel()
    
    // Timer
    private let refreshTimer = Timer.publish(every: 10, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                NewHeader(pageName: "Terminal")

                TerminalTabs()
                    .padding(.top, normalizeHeight(20))
                    .padding(.horizontal, normalizeWidth(16))

                contentSection // Kartları buraya ayırdık (Aşağıya bakınız)

                actionButtonSection // Butonu buraya ayırdık
                
                TerminalNumpad(
                    input: $vm.numpadValue,
                    maxValue: vm.calculateMaxNumpadValue(snapshot: marketplaceVM.pairSnapshot)
                )
                .padding(.top, normalizeHeight(10))
                .padding(.horizontal, normalizeWidth(16))

                Spacer()
            }
        }
        .onAppear(perform: setupView)
        .onReceive(refreshTimer) { _ in refreshData() }
        .sheet(isPresented: $vm.showSelectPairSheet) {
            SelectPairSheet { pair in self.handlePairSelection(pair) }
        }
        .sheet(isPresented: $vm.showSuccessSheet) { successSheetContent }
        .sheet(isPresented: $vm.showErrorSheet) { errorSheetContent }
        // Hata ve Logic dinleyicilerini tek bir modifier grubuna alabiliriz
        .modifier(TerminalLogicListeners(vm: vm, marketplaceVM: marketplaceVM, requestQuote: requestMarketQuote))
    }
}

// MARK: - Subviews & Components Extraction
// View body'sini okumayı kolaylaştırmak için parçalara bölüyoruz.
extension NewTerminalView {
    
    var contentSection: some View {
        Group {
            TerminalMerchantsCard(
                pair: vm.selectedPair,
                userItem: vm.isBuyMode ? vm.quoteUserItem : vm.baseUserItem,
                isBuyMode: vm.isBuyMode,
                action: { vm.showSelectPairSheet = true }
            )
            .padding(.top, normalizeHeight(10))
            .zIndex(0)

            TerminalValueCard(
                valueText: vm.numpadValue,
                baseImageUrl: vm.selectedPair?.baseItemImageUrl,
                estimatedText: estimatedTotalText
            )
            .padding(.top, normalizeHeight(3))
            .zIndex(1)

            TerminalCashCard(
                isBuyMode: $vm.isBuyMode,
                pair: vm.selectedPair,
                userItem: vm.isBuyMode ? vm.baseUserItem : vm.quoteUserItem,
                valueText: vm.numpadValue,
                estimatedText: estimatedTotalText
            )
            .padding(.top, normalizeHeight(3))
            .zIndex(1)
            
            TerminalCashCardInfo(
                pair: vm.selectedPair,
                snapshot: marketplaceVM.pairSnapshot
            )
            .padding(.top, normalizeHeight(1))
        }
        .padding(.horizontal, normalizeWidth(16))
    }
    
    var actionButtonSection: some View {
        NewActionButton(
            name: vm.isBuyMode ? "BUY" : "SELL",
            backgroundColor: vm.isBuyMode ? Color(hex: "0E7471") : .colorPrimary2,
            action: executeTrade
        )
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
    }
    
    var successSheetContent: some View {
        Image_TextSheet(imageName: "success-2", text: "Item bought successfully!")
            .presentationDetents([.height(200)])
            .onDisappear { handleSheetDismiss() }
    }
    
    var errorSheetContent: some View {
        Image_TextSheet(imageName: "error", text: "Something went wrong!")
            .presentationDetents([.height(200)])
            .onDisappear { handleSheetDismiss() }
    }
}

// MARK: - Logic & Actions
// Karmaşık fonksiyonları extension içine alıyoruz.
extension NewTerminalView {
    
    private func setupView() {
        DispatchQueue.main.async { userVM.getUserWallet() }
        if marketplaceVM.pairs.isEmpty { marketplaceVM.getPairs() }
    }
    
    private func refreshData() {
        if let pair = vm.selectedPair {
            marketplaceVM.getPairSnapshot(pairId: pair.id)
            requestMarketQuote()
        }
    }
    
    private func handlePairSelection(_ pair: PairData) {
        vm.selectedPair = pair
        vm.reset()
        marketplaceVM.marketQuote = nil
        userVM.cancellables.removeAll()

        marketplaceVM.getPairSnapshot(pairId: pair.id)
        
        // Fetch Base Item
        userVM.fetchSingleItem(itemId: pair.baseItemId)
            .receive(on: DispatchQueue.main)
            .sink { vm.baseUserItem = $0 }
            .store(in: &userVM.cancellables)

        // Fetch Quote Item
        if pair.quoteAsset != "USD", let quoteId = pair.quoteItemId {
            userVM.fetchSingleItem(itemId: quoteId)
                .receive(on: DispatchQueue.main)
                .sink { vm.quoteUserItem = $0 }
                .store(in: &userVM.cancellables)
        }
        vm.showSelectPairSheet = false
    }
    
    // Devasa Buton Logic'ini buraya aldık
    private func executeTrade() {
        guard let qty = Int(vm.numpadValue), qty > 0,
              let tradePairId = marketplaceVM.pairSnapshot?.tradePairId else { return }
        
        let completion = {
            userVM.getUserWallet(forceRefresh: true) {
                userVM.getUserItems(forceRefresh: true)
                vm.showSuccessSheet = true
                marketplaceVM.getPairs()
                if let current = vm.selectedPair { handlePairSelection(current) }
                requestMarketQuote()
            }
        }

        if vm.isBuyMode {
            marketplaceVM.buyAnItem(tradePairId: tradePairId, quantity: qty) {
                completion()
            }
        } else {
            marketplaceVM.sellAnItem(tradePairId: tradePairId, quantity: qty) {
                completion()
            }
        }
    }
    
    private func handleSheetDismiss() {
        vm.numpadValue = "0"
        marketplaceVM.marketQuote = nil
        marketplaceVM.pairSnapshot = nil
        if let pair = vm.selectedPair {
            marketplaceVM.getPairSnapshot(pairId: pair.id)
        }
    }
    
    private func requestMarketQuote() {
        guard let pair = vm.selectedPair, let qty = Int(vm.numpadValue), qty > 0 else { return }
        marketplaceVM.getMarketQuote(
            tradePairId: pair.id,
            side: vm.isBuyMode ? "BUY" : "SELL",
            quantity: String(qty)
        )
    }
    
    private var estimatedTotalText: String? {
        guard let quote = marketplaceVM.marketQuote,
              quote.tradePairId == vm.selectedPair?.id else { return nil }
        return quote.estimatedTotal
    }
}

// MARK: - Logic Listeners Modifier
// onChange kalabalığını temizlemek için özel bir modifier
struct TerminalLogicListeners: ViewModifier {
    @ObservedObject var vm: NewTerminalViewModel
    var marketplaceVM: MarketPlaceViewModel
    var requestQuote: () -> Void
    
    func body(content: Content) -> some View {
        content
            .onChange(of: marketplaceVM.isBuyAnItemError) { _, val in
                if let msg = val { vm.errorText = msg; vm.showErrorSheet = true }
            }
            .onChange(of: marketplaceVM.isSellAnItemError) { _, val in
                if let msg = val { vm.errorText = msg; vm.showErrorSheet = true }
            }
            .onChange(of: vm.isBuyMode) { _, _ in
                // refreshUserItems mantığını buraya veya handlePairSelection'a taşıyabilirsiniz
                vm.clampNumpad(snapshot: marketplaceVM.pairSnapshot)
                requestQuote()
            }
            .onChange(of: marketplaceVM.pairSnapshot?.tradePairId) { _, _ in
                vm.clampNumpad(snapshot: marketplaceVM.pairSnapshot)
                requestQuote()
            }
            .onChange(of: vm.numpadValue) { _, val in
                if (Int(val) ?? 0) <= 0 { marketplaceVM.marketQuote = nil }
                requestQuote()
            }
    }
}
