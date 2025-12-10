//
//  OrdersList.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 30.10.2025.
//

import SwiftUI

struct OrdersList: View {
    @EnvironmentObject var orderVM: OrderViewModel
    @EnvironmentObject var pricesVM: PricesViewModel
    @State private var selectedOrder: Order?
    @State private var takeProfit: String = ""
    @FocusState private var takeProfitFocused: Bool
    @State private var stopLoss: String = ""
    @FocusState private var stopLossFocused: Bool
    var mode: String? = "MARKET"
    
    private func getSideLabel(for order: Order) -> String {
        if order.side == "LONG" {
            if order.leverage == 1 {
                return "SPOT"
            }else{
                return "BULL"
            }
        }else {
            return "BEAR"
        }
    }
    
    private func getLeverageLabel(for order: Order) -> String {
        if order.side == "LONG" {
            if order.leverage == 1 {
                return "HOLD"
            }else{
              return "\(order.leverage)X"
            }
        }else{
            return "\(order.leverage)X"
        }
    }
    
    var body: some View {
        let items = orderVM.orders
        LazyVStack {
            if items.isEmpty && !orderVM.isRefreshing {
                Image("noData")
                    .resizable()
                    .frame(
                        width: normalizeWidth(
                            26
                        ),
                        height: normalizeHeight(
                            31
                        )
                    )
                    .padding(
                        .top,
                        normalizeHeight(10)
                    )
                Text("There is no order yet.")
                    .font(
                        .dmSans(
                            normalize(12),
                            weight: .light
                        )
                    )
                    .foregroundStyle(
                        .colorTextMutedDark2
                    )
            } else {
                ForEach(items) { order in
                    let p = pricesVM.price(of: order.symbol) ?? 0
                    OrdersCard(
                        coinName: prettySymbol(order.symbol),
                        leverage: getLeverageLabel(for: order),
                        side: getSideLabel(for: order),
                        sideColor: order.side == "LONG"
                            ? .colorPrimary1 : .colorError,
                        sizeUsd: formattedPrice(order.sizeUsd),
                        marginUsd: formattedPrice(order.marginUsd),
                        limitPrice: formattedPrice(order.price),
                        currentPrice:
                            formattedPrice(p),
                        tpSl: {
                            //MARK: tpSl Action
                            selectedOrder = order
                        },
                        cancelOrder: {
                            //MARK: Cancel Order
                            orderVM.cancelOrder(id: order.id) {
                                orderVM.refreshOrders(
                                    targetStatus: "PENDING",
                                    mode: mode,
                                    forceRefresh: true
                                )
                            }
                        }
                    )
                    .onAppear {
                        if let idx = items.firstIndex(where: {
                            $0.id == order.id
                        }), idx >= items.count - 3 {
                            orderVM.loadMoreOrders(
                                targetStatus: "PENDING",
                                mode: mode
                            )
                        }
                    }
                }
                if orderVM.isLoadingMore {
                    ProgressView()
                        .tint(.colorPrimary1)
                        .padding(
                            .top,
                            normalizeHeight(10)
                        )
                }
            }
        }
        .overlay {
            if orderVM.isRefreshing {
                ProgressView()
                    .tint(.colorPrimary1)
                    .padding(
                        .top,
                        normalizeHeight(20)
                    )
            }
        }
        .onAppear {
            Task { @MainActor in
                pricesVM.startTracking(symbols: Set(items.map(\.symbol)))
            }
        }
        .onChange(of: items.map(\.symbol)) { _, syms in
            Task { @MainActor in
                pricesVM.startTracking(symbols: Set(syms))
            }
        }
        .onChange(
            of: orderVM.editOrderError,
            { _, err in
                if err != nil {
                    selectedOrder = nil
                }
            }
        )
        .sheet(item: $selectedOrder) {
            takeProfit = ""
            stopLoss = ""
        } content: { order in
            TpSlSheet(
                selectedOrder: $selectedOrder,
                takeProfit: $takeProfit,
                stopLoss: $stopLoss,
                cancelAction: {
                    selectedOrder = nil
                    takeProfit = ""
                    stopLoss = ""
                }
            )
        }
        .sheet(
            isPresented: Binding<Bool>(
                get: { orderVM.editOrderError != nil },
                set: { presented in
                    if !presented { orderVM.editOrderError = nil }
                }
            ),
            onDismiss: {
                takeProfit = ""
                stopLoss = ""
                selectedOrder = nil
            }
        ) {
            Image_TextSheet(
                imageName: "error",
                text: (orderVM.editOrderError ?? "Unknown Error")
            )
            .presentationDetents([.height(normalizeHeight(212))])
            .presentationDragIndicator(.visible)
        }
    }
}

#Preview {
    OrdersList()
        .environmentObject(OrderViewModel())
        .environmentObject(PricesViewModel())
}
