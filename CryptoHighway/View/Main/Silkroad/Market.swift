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

    @FocusState private var isLimitFocused: Bool
    @FocusState private var isCoinFocused: Bool

    private func toBackend(_ s: String) -> String {
        let up = s.uppercased()
        return up.hasSuffix("USDT") ? up : up + "USDT"
    }

    var body: some View {
//        GeometryReader { geo in
//            ZStack {
//                Color.colorBackgroundDark
//                    .ignoresSafeArea()
//
//                ScrollViewReader { proxy in
//                    VStack(spacing: 0) {
//                        Header(pageName: "Market") {
//                            router.pushProfile(from: .crypto)
//                        }
//
//                        ScoreHeading()
//                            .onTapGesture {
//                                withAnimation {
//                                    proxy.scrollTo("top", anchor: .top)
//                                }
//                            }
//
//                        TimeButtons(
//                            intervals: $selectedIntervals,
//                            selectedTime: $selectedTime,
//                            moreAction: {
//                                showIntervals = true
//                            },
//                            onAnyTap: {
//                                withAnimation {
//                                    proxy.scrollTo("top", anchor: .top)
//                                }
//                            }
//                        )
//                        .padding(.leading, normalizeWidth(16))
//                        .padding(.trailing, normalizeWidth(100))
//                        .padding(.top, normalizeHeight(30))
//
//                        FavoritesCoinsAndSearch(
//                            selectedSymbol: $selectedSymbol,
//                            action: {
//                                searchFavorite = true
//                            },
//                            onAnyTap: {
//                                withAnimation {
//                                    proxy.scrollTo("top", anchor: .top)
//                                }
//                            }
//                        )
//                        .padding(.horizontal, normalizeWidth(16))
//                        .padding(.top, normalizeHeight(7))
//
//                        ScrollView(showsIndicators: false) {
//                            LazyVStack(
//                                spacing: 0,
//                                pinnedViews: [.sectionHeaders]
//                            ) {
//                                Color.clear
//                                    .frame(height: 1)
//                                    .id("top")
//
//                                PriceLineChart(
//                                    symbol: "\(selectedSymbol)USDT",
//                                    interval: selectedTime,
//                                    backfillLimit: 100
//                                )
//                                .padding(.horizontal, normalizeWidth(16))
//                                .padding(.top, normalizeHeight(7))
//
//                                CoinAction(
//                                    text: selectedSymbol,
//                                    pnl: formattedPnl(
//                                        binanceVM.dayChangePct
//                                    ),
//                                    current: formattedPrice(binanceVM.lastPrice)
//                                )
//                                .padding(.top, normalizeHeight(16))
//                                .padding(.horizontal, normalizeWidth(16))
//
//                                LeverageLimitMarket(
//                                    value: $value,
//                                    limitInput: $limitInput,
//                                    selection: $selection,
//                                    marginUsdInput: $marginUsdInput,
//                                    coinValue: $coinValue
//                                )
//
//                                ActionButton(
//                                    shortAction: {
//                                        //Short Action
//                                        orderVM.createOrder(
//                                            symbol: "\(selectedSymbol)USDT",
//                                            side: "SHORT",
//                                            type: selection == 0
//                                                ? "LIMIT" : "MARKET",
//                                            mode: "MARKET",
//                                            marginUsd: "\(Int(coinValue))",
//                                            price: selection == 0
//                                                ? payloadString(
//                                                    from: limitInput
//                                                ) : nil,
//                                            leverage: Int(value)
//                                        ) {
//                                            handleOrderSuccess()
//                                        }
//                                    },
//                                    longAction: {
//                                        //Long Action
//                                        orderVM.createOrder(
//                                            symbol: "\(selectedSymbol)USDT",
//                                            side: "LONG",
//                                            type: selection == 0
//                                                ? "LIMIT" : "MARKET",
//                                            mode: "MARKET",
//                                            marginUsd: "\(Int(coinValue))",
//                                            price: selection == 0
//                                                ? payloadString(
//                                                    from: limitInput
//                                                ) : nil,
//                                            leverage: Int(value)
//                                        ) {
//                                            handleOrderSuccess()
//                                        }
//                                    }
//                                )
//                                .disabled(orderVM.isLoadingCreate)
//                                .padding(.top, normalizeWidth(12))
//
//                                Section {
//
//                                    if orderSelection == 0 {
//                                        //MARK: Positions List
//                                        PositionsList(mode: "MARKET")
//                                    } else if orderSelection == 1 {
//                                        //MARK: Orders List
//                                        OrdersList(mode: "MARKET")
//                                    } else {
//                                        TradesList(mode: "MARKET")
//                                    }
//
//                                    Spacer()
//                                } header: {
//                                    HStack {
//                                        UnderlineSegmentedPicker(
//                                            selection: $orderSelection,
//                                            items: [
//                                                "Positions", "Orders", "Trades",
//                                            ]
//                                        )
//
//                                        CloseBearBullButton(
//                                            action: {
//                                                //MARK: Close Bear
//                                            },
//                                            text: "Close\n Bear"
//                                        )
//
//                                        CloseBearBullButton(
//                                            action: {
//                                                //MARK: Close Bull
//                                            },
//                                            text: "Close\n Bull"
//                                        )
//
//                                        CloseBearBullButton(
//                                            action: {
//                                                //MARK: Close All
//                                            },
//                                            text: "Close\n All"
//                                        )
//
//                                    }
//                                    .padding(.horizontal, normalizeWidth(16))
//                                    .padding(.top, normalizeWidth(16))
//                                    .background(Color.colorBackgroundDark)
//                                }
//                            }
//                        }
//                        .id(orderSelection)
//
//                        Spacer()
//                    }
//                }
//            }
//            .onTapGesture {
//                hideKeyboard()
//            }
//            .onAppear {
//                positionsVM.refreshPositions(
//                    targetStatus: "OPEN",
//                    mode: "MARKET"
//                )
//                favoritesVM.refreshFavorites()
//
//                Task {
//                    try? await Task.sleep(nanoseconds: 500_000_000)
//                    positionsVM.refreshPositions(
//                        targetStatus: "CLOSED",
//                        mode: "MARKET"
//                    )
//
//                    if orderVM.orders.isEmpty {
//                        orderVM.refreshOrders(
//                            targetStatus: "PENDING",
//                            mode: "MARKET"
//                        )
//                    }
//                }
//
//                let favoritesSymbols = favoritesVM.favorites.map {
//                    toBackend($0.coin)
//                }
//                var allSymbols = Set(favoritesSymbols)
//                allSymbols.insert("\(selectedSymbol)USDT")
//                pricesVM.startTracking(symbols: allSymbols)
//            }
//            .onDisappear {
//                isLimitFocused = false
//                isCoinFocused = false
//                orderPlacedSheet = false
//                showIntervals = false
//                searchFavorite = false
//
//                Task.detached {
//                    RealTimeCenter.shared.service.updatePnlPositions([])
//                }
//            }
//            .onChange(of: orderSelection) { _, sel in
//                // Önceki task'ı iptal et (hızlı geçişlerde)
//                selectionDebounceTask?.cancel()
//
//                // 200ms debounce ekle
//                selectionDebounceTask = Task {
//                    try? await Task.sleep(nanoseconds: 200_000_000)  // 200ms
//
//                    guard !Task.isCancelled else { return }
//
//                    await MainActor.run {
//                        handleTabSelection(sel)
//                    }
//                }
//            }
//            .onChange(of: favoritesVM.favorites.map(\.coin)) { _, coins in
//                let set = Set(coins.map(toBackend))
//                if !set.isEmpty {
//                    pricesVM.startTracking(symbols: set)
//                }
//            }
//            .onChange(of: selectedSymbol) { _, sym in
//                pricesVM.startTracking(symbols: ["\(sym)USDT"])
//            }
//            .sheet(isPresented: $searchFavorite) {
//                SearchAndFavoritesSheet(
//                    searchSelection: $searchSelection,
//                    searchText: $searchText
//                )
//                .presentationDragIndicator(.visible)
//            }
//            .sheet(isPresented: $showIntervals) {
//                IntervalsSheet(selected: $selectedIntervals)
//                    .presentationDragIndicator(.visible)
//            }
//            .sheet(
//                isPresented: $orderPlacedSheet,
//                onDismiss: {
//                    orderPlacedSheet = false
//                }
//            ) {
//                Image_TextSheet(
//                    imageName: "success-2",
//                    text: "Order Placed!\n You can view it in Open Orders."
//                )
//                .presentationDetents([.height(normalizeHeight(212))])
//                .presentationDragIndicator(.visible)
//            }
//            .sheet(
//                isPresented: Binding<Bool>(
//                    get: { orderVM.createError != nil },
//                    set: { presented in
//                        if !presented { orderVM.createError = nil }
//                    }
//                ),
//                onDismiss: {
//                    clearAll()
//                }
//            ) {
//                Image_TextSheet(
//                    imageName: "error",
//                    text: (orderVM.createError ?? "Unknown Error")
//                )
//                .presentationDetents([.height(normalizeHeight(212))])
//                .presentationDragIndicator(.visible)
//            }
//        }
        EmptyView()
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
}

extension Market {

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
        clearAll()
        orderPlacedSheet = true
    }

    //MARK: Handle Tab Selection
    private func handleTabSelection(_ selection: Int) {
        switch selection {
        case 0:  // Positions (OPEN)
            // Cache varsa oradan gelir, yoksa network'ten çeker
            positionsVM.refreshPositions(targetStatus: "OPEN", mode: "MARKET")

        case 1:  // Orders (PENDING)
            // Cache varsa oradan gelir, yoksa network'ten çeker
            orderVM.refreshOrders(targetStatus: "PENDING", mode: "MARKET")

        case 2:  // Trades (CLOSED)
            // Cache varsa oradan gelir, yoksa network'ten çeker
            positionsVM.refreshPositions(targetStatus: "CLOSED", mode: "MARKET")

        default:
            break
        }
    }
}
