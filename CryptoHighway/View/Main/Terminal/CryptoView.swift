//
//  CryptoView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI

struct CryptoView: View {
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var realTimeVM: RealTimeViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var orderVM = OrderViewModel()
    @State private var selectedCoin: String = "SOL"
    @State private var selectedInterval: String = "1D"
    @State private var selectedOption: String = "Positions"
    @State private var orderPlacedSheet: Bool = false
    @State private var showTradeSheet: Bool = false
    @State private var tradeIsShort: Bool = true
    @State private var showBarbellWarning: Bool = false
    @State private var showRealizeSheet: Bool = false

    private var symbol: String {
        switch selectedCoin {
        case "ETH": return "ETHUSDT"
        case "BTC": return "BTCUSDT"
        default: return "SOLUSDT"
        }
    }


    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

        VStack(spacing: 0) {

            HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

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
                            price: marketVM.lastPrice,
                            change: marketVM.dayChange,
                            changePct: marketVM.dayChangePct,
                            high24: marketVM.day24High,
                            low24: marketVM.day24Low,
                            vol24: marketVM.day24Vol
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
                            selectedTime: $selectedInterval
                        )
                        .padding(.top, normalizeHeight(16))
                        .padding(.horizontal, normalizeWidth(16))

                        ///Chart
                        TradingChart(
                            candles: marketVM.candles,
                            symbol: symbol,
                            interval: selectedInterval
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
                    HStack(spacing: normalizeWidth(12)) {
                        CustomButton(
                            // Plan §57 PASS 2 — Apple-safe terminology
                            title: "Long",
                            bgColor: .colorPrimary2,
                            textColor: Color(hex: "020E14"),
                            cornerRadius: 12
                        ) {
                            if userVM.wallet?.isBarbellActive == true {
                                tradeIsShort = false
                                showTradeSheet = true
                            } else {
                                showBarbellWarning = true
                            }
                        }
                        CustomButton(
                            // Plan §57 PASS 2 — Apple-safe terminology
                            title: "Short",
                            bgColor: .brandTunes500,
                            textColor: Color(hex: "020E14"),
                            cornerRadius: 12
                        ) {
                            if userVM.wallet?.isBarbellActive == true {
                                tradeIsShort = true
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
                    marketVM.start(
                        symbol: symbol,
                        interval: selectedInterval,
                        forceRefresh: true
                    )
                }
                .onChange(of: selectedInterval) { _, _ in
                    marketVM.start(
                        symbol: symbol,
                        interval: selectedInterval,
                        forceRefresh: true
                    )
                }
                .onAppear {

                    marketVM.start(
                        symbol: symbol,
                        interval: selectedInterval
                    )
                    handleRefresh(isForced: false)
                }
                .onDisappear {
                    marketVM.stop()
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
                    LongShortSheet(coinName: selectedCoin, isShort: tradeIsShort)
                        .id(tradeIsShort)
                        .presentationDetents([.large])
                        .presentationDragIndicator(.visible)
                }
                .sheet(isPresented: $showBarbellWarning) {
                    VStack(spacing: normalizeHeight(20)) {
                        Image(systemName: "exclamationmark.shield.fill")
                            .font(.system(size: normalize(48)))
                            .foregroundStyle(Color.orange)

                        Text("Barbell Strategy Required")
                            .font(.system(size: normalize(18), weight: .bold))
                            .foregroundStyle(.white)

                        Text("Activate Barbell in Wallet to start trading.")
                            .font(.system(size: normalize(14)))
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

            // Plan §60 PASS 6 — Apple-safe inline disclaimer footer
            TradingDisclaimerFooter()

        }  // VStack
        }  // ZStack
        // Plan §60 — Pro tab post-launch açıldığında otomatik çalışır
        .pageTitle("Crypto Market")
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
                .fill(Color(hex: "020E14"))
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
                .font(.system(size: normalize(52)))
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
                    Text("uPNL")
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
                    .fill(Color(hex: "020E14"))
            )
            .padding(.horizontal, normalizeWidth(24))

            Text("Closes all \(count) position\(count == 1 ? "" : "s") at current prices. P1X balance updates.")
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
