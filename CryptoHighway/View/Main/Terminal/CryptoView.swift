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
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var realTimeVM: RealTimeViewModel
    @Environment(OrderViewModel.self) var orderVM
    @State private var selectedCoin: String = "SOL"
    @State private var selectedInterval: String = "1m"
    @State private var selectedOption: String = "Positions"
    @State private var isLineChart: Bool = false
    @State private var orderPlacedSheet: Bool = false
    @State private var showTradeSheet: Bool = false
    @State private var tradeIsLong: Bool = true
    @State private var showBarbellWarning: Bool = false
    @State private var showRealizeSheet: Bool = false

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
        case "ALL": return "1w"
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
        case "ALL": return 1000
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

                        /// uPNL Bar — only when there are open positions
                        if !positionsVM.openPositions.isEmpty {
                            uPnlBar
                                .onTapGesture { showRealizeSheet = true }
                                .padding(.horizontal, normalizeWidth(16))
                                .padding(.top, normalizeHeight(8))
                        }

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
                            title: "S",
                            bgColor: Color(hex: "402027"),
                            textColor: Color(hex: "FF4F58"),
                            cornerRadius: 12
                        ) {
                            if userVM.wallet?.isBarbellActive == true {
                                tradeIsLong = false
                                showTradeSheet = true
                            } else {
                                showBarbellWarning = true
                            }
                        }
                        CustomButton(
                            title: "L",
                            bgColor: Color(hex: "00433B"),
                            textColor: Color(hex: "00CD87"),
                            cornerRadius: 12
                        ) {
                            if userVM.wallet?.isBarbellActive == true {
                                tradeIsLong = true
                                showTradeSheet = true
                            } else {
                                showBarbellWarning = true
                            }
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
                    isPresented: $showTradeSheet,
                    onDismiss: {
                        handleRefresh(isForced: true)
                        userVM.getUserWallet(forceRefresh: true)
                    }
                ) {
                    LongShortSheet(coinName: selectedCoin, isLong: tradeIsLong)
                        .id(tradeIsLong)
                        .presentationDetents([.large])
                        .presentationDragIndicator(.visible)
                }
                .sheet(isPresented: $showBarbellWarning) {
                    VStack(spacing: normalizeHeight(20)) {
                        Image(systemName: "exclamationmark.shield.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(Color.orange)

                        Text("Barbell Strategy Required")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)

                        Text("Activate Barbell Strategy in your Wallet to start trading positions manually.")
                            .font(.system(size: 14))
                            .foregroundStyle(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, normalizeWidth(24))

                        CustomButton(
                            title: "Go to Wallet",
                            bgColor: Color.colorPrimary1,
                            textColor: .white,
                            cornerRadius: 12
                        ) {
                            showBarbellWarning = false
                            router.pushWallet()
                        }
                        .padding(.horizontal, normalizeWidth(32))
                    }
                    .padding(.vertical, normalizeHeight(32))
                    .presentationDetents([.height(normalizeHeight(300))])
                    .presentationDragIndicator(.visible)
                    .presentationBackground(Color.colorTabBar)
                }
                .sheet(isPresented: $showRealizeSheet) {
                    realizeSheet
                        .presentationDetents([.medium])
                        .presentationDragIndicator(.visible)
                        .presentationBackground(Color.colorTabBar)
                }
            }  // ScrollViewReader
            .frame(maxHeight: .infinity)

        }  // VStack
    }

    // MARK: - uPNL Bar

    private var uPnlBar: some View {
        let pnl = realTimeVM.unrealizedPnl
        let isPositive = pnl >= 0
        let pnlColor: Color = pnl == 0 ? .colorTextDark.opacity(0.5) : (isPositive ? .colorPrimary1 : .colorError)
        let pnlSign = isPositive && pnl != 0 ? "+" : ""
        let pnlString = String(format: "%@$%.2f", pnlSign, NSDecimalNumber(decimal: abs(pnl)).doubleValue)

        return HStack(spacing: normalizeWidth(8)) {
            Text("uPNL")
                .font(.inter(normalize(12), weight: .semibold))
                .foregroundStyle(.colorTextDark.opacity(0.5))

            Text(pnlString)
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(pnlColor)
                .contentTransition(.numericText(countsDown: pnl < 0))
                .animation(.easeInOut(duration: 0.3), value: pnl)

            Spacer()

            Text("\(positionsVM.openPositions.count) open")
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.4))

            Image(systemName: "chevron.right")
                .font(.system(size: normalize(10), weight: .semibold))
                .foregroundStyle(.colorTextDark.opacity(0.3))
        }
        .padding(.vertical, normalizeHeight(8))
        .padding(.horizontal, normalizeWidth(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(pnlColor.opacity(0.06))
        )
    }

    // MARK: - Realize Sheet

    private var realizeSheet: some View {
        let pnl = realTimeVM.unrealizedPnl
        let isPositive = pnl >= 0
        let pnlColor: Color = pnl == 0 ? .colorTextDark.opacity(0.5) : (isPositive ? .colorPrimary1 : .colorError)
        let pnlSign = isPositive && pnl != 0 ? "+" : ""
        let pnlString = String(format: "%@$%.2f", pnlSign, NSDecimalNumber(decimal: abs(pnl)).doubleValue)
        let count = positionsVM.openPositions.count

        return VStack(spacing: normalizeHeight(20)) {
            Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                .font(.system(size: 52))
                .foregroundStyle(pnlColor)
                .padding(.top, normalizeHeight(8))

            Text("Realize All Positions")
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(.white)

            VStack(spacing: normalizeHeight(12)) {
                HStack {
                    Text("Open Positions")
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    Spacer()
                    Text("\(count)")
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(.white)
                }

                Divider().background(.colorTextDark.opacity(0.1))

                HStack {
                    Text("Unrealized PNL")
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    Spacer()
                    Text(pnlString)
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(pnlColor)
                }
            }
            .padding(normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.white.opacity(0.05))
            )
            .padding(.horizontal, normalizeWidth(24))

            Text("This will close all \(count) open position\(count == 1 ? "" : "s") at current market prices. Your realized profit or loss will be reflected in your wallet balance.")
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.5))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(32))

            CustomButton(
                title: positionsVM.isClosingAllPositions ? "Realizing..." : "Yes, Realize All",
                bgColor: pnlColor,
                textColor: .white,
                cornerRadius: 12
            ) {
                positionsVM.closeAllPositions {
                    showRealizeSheet = false
                    handleRefresh(isForced: true)
                    userVM.getUserWallet(forceRefresh: true)
                }
            }
            .disabled(positionsVM.isClosingAllPositions)
            .opacity(positionsVM.isClosingAllPositions ? 0.6 : 1)
            .padding(.horizontal, normalizeWidth(32))

            Spacer()
        }
        .padding(.top, normalizeHeight(24))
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
