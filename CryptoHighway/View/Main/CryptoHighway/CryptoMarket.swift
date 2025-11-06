//
//  CryptoMarket.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct CryptoMarket: View {
    @EnvironmentObject private var router: MainFlowRouter
    @StateObject private var binanceVM = BinanceViewModel()
    @StateObject private var userVM = UserViewModel()
    @StateObject private var orderVM = OrderViewModel()
    @StateObject private var positionsVM = PositionsViewModel()
    @StateObject private var favoritesVM = FavoritesViewModel()
    @StateObject private var symbolSearchVM = SymbolSearchViewModel()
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

    @FocusState private var isLimitFocused: Bool
    @FocusState private var isCoinFocused: Bool

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorBackgroundDark
                    .ignoresSafeArea()

                ScrollViewReader { proxy in
                    VStack(spacing: 0) {
                        Header(pageName: "CryptoMarket") {
                            router.pushProfile(from: .crypto)
                        }

                        ScoreHeading()
                            .environmentObject(userVM)
                            .onTapGesture {
                                withAnimation {
                                    proxy.scrollTo("top", anchor: .top)
                                }
                            }

                        TimeButtons(
                            intervals: $selectedIntervals,
                            selectedTime: $selectedTime,
                            moreAction: {
                                showIntervals = true
                            },
                            onAnyTap: {
                                withAnimation {
                                    proxy.scrollTo("top", anchor: .top)
                                }
                            }
                        )
                        .padding(.leading, normalizeWidth(16))
                        .padding(.trailing, normalizeWidth(100))
                        .padding(.top, normalizeHeight(30))

                        FavoritesCoinsAndSearch(
                            selectedSymbol: $selectedSymbol,
                            action: {
                                searchFavorite = true
                            },
                            onAnyTap: {
                                withAnimation {
                                    proxy.scrollTo("top", anchor: .top)
                                }
                            }
                        )
                        .environmentObject(favoritesVM)
                        .environmentObject(symbolSearchVM)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(7))

                        ScrollView(showsIndicators: false) {
                            LazyVStack(
                                spacing: 0,
                                pinnedViews: [.sectionHeaders]
                            ) {
                                Color.clear
                                    .frame(height: 1)
                                    .id("top")

                                PriceLineChart(
                                    symbol: "\(selectedSymbol)USDT",
                                    interval: selectedTime,
                                    backfillLimit: 100
                                )
                                .padding(.horizontal, normalizeWidth(16))
                                .padding(.top, normalizeHeight(7))
                                .environmentObject(binanceVM)

                                CoinAction(
                                    text: selectedSymbol,
                                    pnl: formattedPnl(
                                        binanceVM.dayChangePct
                                    ),
                                    current: formattedPrice(binanceVM.lastPrice)
                                )
                                .padding(.top, normalizeHeight(16))
                                .padding(.horizontal, normalizeWidth(16))

                                HStack {
                                    Text("1x")
                                        .font(
                                            .dmSans(
                                                normalize(14),
                                                weight: .medium
                                            )
                                        )
                                        .foregroundStyle(.colorTextMutedDark2)

                                    LinearDotsSlider(
                                        value: $value,
                                        tickCount: 5,
                                        trackHeight: 2,
                                        thumbSize: 8,
                                        dotSize: 6,
                                        valueLabel: { v in "\(Int(v))x" }
                                    )
                                    .padding(.horizontal)

                                    Text("1000x")
                                        .font(
                                            .dmSans(
                                                normalize(14),
                                                weight: .medium
                                            )
                                        )
                                        .foregroundStyle(.colorTextMutedDark2)
                                }
                                .padding(.horizontal)
                                .padding(.top, normalizeHeight(13))

                                HStack(alignment: .top) {
                                    VStack {
                                        CustomRoundedTextField(
                                            value: $limitInput,
                                            placeholder:
                                                "\(formattedPrice(binanceVM.lastPrice))",
                                            isFocused: $isLimitFocused
                                        )
                                        .disabled(selection == 0 ? false : true)

                                        LimitMarketPicker(
                                            items: ["Limit", "Market"],
                                            selection: $selection
                                        )
                                        .onChange(of: selection) {
                                            _,
                                            newValue in
                                            if newValue == 0 {
                                                DispatchQueue.main.async {
                                                    isLimitFocused = true
                                                }
                                            } else {
                                                isLimitFocused = false
                                            }
                                        }
                                    }

                                    Spacer()

                                    VStack {
                                        CustomRoundedTextField(
                                            value: $marginUsdInput,
                                            placeholder: "\(Int(coinValue))",
                                            isFocused: $isCoinFocused
                                        )
                                        .onChange(of: marginUsdInput) {
                                            _,
                                            newValue in
                                            if let num = Double(newValue),
                                                num != coinValue
                                            {
                                                coinValue = num
                                            }
                                        }

                                        LinearDotsSlider(
                                            value: $coinValue,
                                            mode: .coin(
                                                min: 1,
                                                max: userVM.wallet?
                                                    .usdBalanceValue ?? 0
                                            ),
                                            tickCount: 5,
                                            trackHeight: 1,
                                            thumbSize: 6,
                                            dotSize: 4
                                        )
                                        .frame(width: normalizeWidth(140))
                                        .onChange(of: coinValue) {
                                            _,
                                            newValue in
                                            let textValue = String(
                                                Int(newValue)
                                            )
                                            if textValue != marginUsdInput {
                                                marginUsdInput = textValue
                                            }
                                        }
                                    }
                                }
                                .padding(.top, normalizeHeight(17))
                                .padding(.horizontal, normalizeWidth(26))

                                ActionButton(
                                    shortAction: {
                                        //Short Action
                                        orderVM.createOrder(
                                            symbol: "\(selectedSymbol)USDT",
                                            side: "SHORT",
                                            type: selection == 0
                                                ? "LIMIT" : "MARKET",
                                            mode: "CRYPTO_MARKET",
                                            marginUsd: "\(Int(coinValue))",
                                            price: selection == 0
                                                ? payloadString(
                                                    from: limitInput
                                                ) : nil,
                                            leverage: Int(value)
                                        ) {
                                            handleOrderSuccess()
                                            orderVM.refreshOrders(
                                                targetStatus: "PENDING"
                                            )
                                        }
                                    },
                                    longAction: {
                                        //Long Action
                                        orderVM.createOrder(
                                            symbol: "\(selectedSymbol)USDT",
                                            side: "LONG",
                                            type: selection == 0
                                                ? "LIMIT" : "MARKET",
                                            mode: "CRYPTO_MARKET",
                                            marginUsd: "\(Int(coinValue))",
                                            price: selection == 0
                                                ? payloadString(
                                                    from: limitInput
                                                ) : nil,
                                            leverage: Int(value)
                                        ) {
                                            handleOrderSuccess()
                                            orderVM.refreshOrders(
                                                targetStatus: "PENDING"
                                            )
                                        }
                                    }
                                )
                                .disabled(orderVM.isLoadingCreate)
                                .padding(.top, normalizeWidth(12))

                                Section {

                                    if orderSelection == 0 {
                                        //MARK: Positions List
                                        PositionsList()
                                            .environmentObject(positionsVM)
                                            .environmentObject(userVM)
                                            .onAppear {
                                                  positionsVM.refreshPositions(targetStatus: "OPEN")
                                              }
                                    } else if orderSelection == 1 {
                                        //MARK: Orders List
                                        OrdersList()
                                            .environmentObject(orderVM)
                                    } else {
                                        TradesList()
                                            .environmentObject(positionsVM)
                                            .onAppear {
                                                  positionsVM.refreshPositions(targetStatus: "CLOSED")
                                              }
                                    }

                                    Spacer()
                                } header: {
                                    HStack {
                                        UnderlineSegmentedPicker(
                                            selection: $orderSelection,
                                            items: [
                                                "Positions", "Orders", "Trades",
                                            ]
                                        )

                                        CloseBearBullButton(
                                            action: {
                                                //MARK: Close Bear
                                            },
                                            text: "Close\n Bear"
                                        )

                                        CloseBearBullButton(
                                            action: {
                                                //MARK: Close Bull
                                            },
                                            text: "Close\n Bull"
                                        )

                                        CloseBearBullButton(
                                            action: {
                                                //MARK: Close All
                                            },
                                            text: "Close\n All"
                                        )

                                    }
                                    .padding(.horizontal, normalizeWidth(16))
                                    .padding(.top, normalizeWidth(16))
                                    .background(Color.colorBackgroundDark)
                                }
                            }
                        }

                        Spacer()
                    }
                }
            }
            .onAppear {
                orderVM.refreshOrders(targetStatus: "PENDING")
                favoritesVM.refreshFavorites()
            }
            .onDisappear {
                positionsVM.cancelAllRequests()
                orderVM.cancelAllRequests()
                userVM.cancelAllRequests()
                binanceVM.stop()
                isLimitFocused = false
                isCoinFocused = false
                orderPlacedSheet = false
                showIntervals = false
                searchFavorite = false

                Task.detached {
                    RealTimeCenter.shared.service.updatePnlPositions([])
                }
            }
            .sheet(isPresented: $searchFavorite) {
                SearchAndFavoritesSheet(
                    searchSelection: $searchSelection,
                    searchText: $searchText
                )
                .environmentObject(favoritesVM)
                .environmentObject(symbolSearchVM)
                .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showIntervals) {
                IntervalsSheet(selected: $selectedIntervals)
                    .presentationDragIndicator(.visible)
            }
            .sheet(
                isPresented: $orderPlacedSheet,
                onDismiss: {
                    orderPlacedSheet = false
                }
            ) {
                Image_TextSheet(
                    imageName: "success-2",
                    text: "Order Placed!\n You can view it in Open Orders."
                )
                .presentationDetents([.height(normalizeHeight(212))])
                .presentationDragIndicator(.visible)
            }
            .sheet(
                isPresented: Binding<Bool>(
                    get: { orderVM.createError != nil },
                    set: { presented in
                        if !presented { orderVM.createError = nil }
                    }
                ),
                onDismiss: {
                    clearAll()
                }
            ) {
                Image_TextSheet(
                    imageName: "error",
                    text: (orderVM.createError ?? "Unknown Error")
                )
                .presentationDetents([.height(normalizeHeight(212))])
                .presentationDragIndicator(.visible)
            }
        }
    }

}

#Preview {
    CryptoMarket()
}

extension CryptoMarket {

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
        clearAll()
        orderPlacedSheet = true
    }
}
