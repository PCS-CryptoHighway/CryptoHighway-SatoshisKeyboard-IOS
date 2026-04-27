//
//  OrdersList.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 30.10.2025.
//

import SwiftUI

struct OrdersList: View {
    @StateObject private var orderVM = OrderViewModel()
    @EnvironmentObject var userVM: UserViewModel
    @State private var selectedOrder: Order?
    @State private var takeProfit: String = ""
    @FocusState private var takeProfitFocused: Bool
    @State private var stopLoss: String = ""
    @FocusState private var stopLossFocused: Bool
    var mode: String? = "MARKET"
    
    var body: some View {
        let items = orderVM.orders
        VStack(spacing: 0) {
            ForEach(items) { order in
                OrdersCard(
                    coinName: prettySymbol(order.symbol),
                    leverage: order.leverage ?? 1,
                    // Plan §60 — formatSide unified UI text
                    side: formatSide(order.side),
                    sideColor: isLongSide(order.side)
                    ? .colorPrimary1 : .colorError,
                    sizeUsd: formattedPrice(order.sizeUsd),
                        marginUsd: formattedPrice(order.marginUsd),
                    limitPrice: formattedPrice(order.price),
                    tpSl: {
                        //MARK: tpSl Action
                        selectedOrder = order
                    },
                    cancelOrder: {
                        //MARK: Cancel Order
                        orderVM.cancelOrder(id: order.id) {
                            userVM.getUserWallet(forceRefresh: true)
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
                
//                PositionsCard(coinName: prettySymbol(order.symbol), leverage: order.leverage ?? 1, side: order.side, sideColor: order.side == "ATTACK" ? .colorPrimary1 : .colorError, sizeUsd: formattedPrice(order.sizeUsd), marginUsd: formattedPrice(order.marginUsd), pnlUsd: <#T##String#>, entryPrice: <#T##String#>, liquidationPrice: <#T##String#>, isButtonVisible: <#T##Bool#>, isActioned: <#T##Bool#>, tpSl: <#T##() -> Void#>, closePosition: <#T##() -> Void#>)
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
        .overlay {
            if orderVM.isRefreshing {
                ProgressView()
                    .padding(
                        .top,
                        normalizeHeight(20)
                    )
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
        
        .environmentObject(UserViewModel())
}
