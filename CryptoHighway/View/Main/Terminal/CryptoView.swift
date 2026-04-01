//
//  CryptoView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI

struct CryptoView: View {
    @EnvironmentObject var binanceVM: BinanceViewModel
    @EnvironmentObject var positionsVM: PositionsViewModel
    @Environment(OrderViewModel.self) var orderVM
    @State private var selectedCoin: String = "SOL"
    @State private var selectedInterval: String = "1m"
    @State private var selectedOption: String = "Positions"
    @State private var isLineChart: Bool = false
    @State private var orderPlacedSheet: Bool = false
    @State private var showLongSheet: Bool = false
    @State private var showShortSheet: Bool = false

    private var symbol: String {
        switch selectedCoin {
        case "ETH": return "ETHUSDT"
        case "BTC": return "BTCUSDT"
        default: return "SOLUSDT"
        }
    }

    private var binanceInterval: String {
        switch selectedInterval {
        case "1D": return "1d"
        case "1W": return "1w"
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
        default: return 200
        }
    }

    var body: some View {
        VStack(spacing: 0) {

            ///Coins (sabit)
            Coins(selectedCoin: $selectedCoin)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.bottom, normalizeHeight(20))
                .padding(.top, normalizeHeight(20))

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {

                        Color.clear.frame(height: 1).id("top")

                        ///Coin Value
                        CoinValue(
                            price: binanceVM.lastPrice,
                            change: binanceVM.dayChange,
                            changePct: binanceVM.dayChangePct,
                            high24: binanceVM.day24High,
                            low24: binanceVM.day24Low,
                            vol24: binanceVM.day24Vol
                        )
                        .padding(.horizontal, normalizeWidth(16))

                        ///Time Select
                        TimeSelect(
                            selectedTime: $selectedInterval,
                            isLineChart: $isLineChart
                        )
                        .padding(.top, normalizeHeight(16))
                        .padding(.horizontal, normalizeWidth(16))

                        ///Chart
                        TradingChart(
                            candles: binanceVM.candles,
                            symbol: symbol,
                            interval: binanceInterval,
                            isLineChart: isLineChart
                        )
                        .frame(height: normalizeHeight(260))
                        .padding(.top, normalizeHeight(12))

                        Color.clear.frame(height: 0).id("listAnchor")

                        ///Sticky section
                        Section {
                            Group {
                                switch selectedOption {
                                case "Positions":
                                    if positionsVM.openPositions.isEmpty
                                        && !positionsVM.isLoadingOpen
                                    {
                                        EmptyListView(
                                            title: "No positions found.",
                                            subtitle:
                                                "Open a trade position now!"
                                        )
                                    } else {
                                        PositionsList()
                                    }
                                case "Open Orders":
                                    if orderVM.orders.isEmpty
                                        && !orderVM.isRefreshing
                                    {
                                        EmptyListView(
                                            title: "No orders found.",
                                            subtitle:
                                                "Open a trade to view orders!"
                                        )
                                    } else {
                                        OrdersList()
                                    }
                                default:
                                    if positionsVM.closedPositions.isEmpty
                                        && !positionsVM.isLoadingClosed
                                    {
                                        EmptyListView(
                                            title: "No trades found.",
                                            subtitle:
                                                "Open a trade to view history!"
                                        )
                                    } else {
                                        TradesList()
                                    }
                                }
                            }
                            .animation(.none, value: selectedOption)
                        } header: {
                            CryptoOptions(selectedOption: $selectedOption)
                                .padding(.horizontal, normalizeWidth(16))
                                .padding(.bottom, normalizeWidth(8))
                                .background(Color.colorTabBar)
                        }
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    HStack {
                        CustomButton(
                            title: "Long",
                            bgColor: Color(hex: "00433B"),
                            textColor: Color(hex: "00CD87"),
                            cornerRadius: 12
                        ) {
                            showLongSheet = true
                        }
                        CustomButton(
                            title: "Short",
                            bgColor: Color(hex: "402027"),
                            textColor: Color(hex: "FF4F58"),
                            cornerRadius: 12
                        ) {
                            showShortSheet = true
                        }
                    }
                    .padding(.top, normalizeHeight(12))
                    .padding(.bottom, normalizeHeight(16))
                    .padding(.horizontal, normalizeWidth(16))
                    .background(Color.colorTabBar)
                }
                .refreshable {
                    handleRefresh(isForced: true)
                }
                .onChange(of: selectedOption) { _, _ in
                    withAnimation {
                        proxy.scrollTo("top", anchor: .top)
                    }
                    handleRefresh(isForced: false)
                }
                .onChange(of: symbol) { _, _ in
                    binanceVM.start(
                        symbol: symbol,
                        interval: binanceInterval,
                        backfillLimit: backfillLimit,
                        forceRefresh: true
                    )
                }
                .onChange(of: selectedInterval) { _, _ in
                    binanceVM.start(
                        symbol: symbol,
                        interval: binanceInterval,
                        backfillLimit: backfillLimit,
                        forceRefresh: true
                    )
                }
                .onAppear {

                    binanceVM.start(
                        symbol: symbol,
                        interval: binanceInterval,
                        backfillLimit: backfillLimit
                    )
                    handleRefresh(isForced: false)
                }
                .onDisappear {
                    binanceVM.stop()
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
                    isPresented: $showLongSheet,
                    onDismiss: { handleRefresh(isForced: true) }
                ) {
                    LongShortSheet(coinName: selectedCoin, initialIsLong: true)
                        .presentationDetents([.large])
                        .presentationDragIndicator(.visible)
                }
                .sheet(
                    isPresented: $showShortSheet,
                    onDismiss: { handleRefresh(isForced: true) }
                ) {
                    LongShortSheet(coinName: selectedCoin, initialIsLong: false)
                        .presentationDetents([.large])
                        .presentationDragIndicator(.visible)
                }
            }  // ScrollViewReader
            .frame(maxHeight: .infinity)

        }  // VStack
    }

    private func handleRefresh(isForced: Bool = false) {
        positionsVM.refreshPositions(
            targetStatus: "OPEN",
            mode: "MARKET",
            forceRefresh: isForced
        )
        positionsVM.refreshPositions(
            targetStatus: "CLOSED",
            mode: "MARKET",
            forceRefresh: isForced
        )
        orderVM.refreshOrders(
            targetStatus: "PENDING",
            mode: "MARKET",
            forceRefresh: isForced
        )
    }

}

#Preview {
    CryptoView()
}
