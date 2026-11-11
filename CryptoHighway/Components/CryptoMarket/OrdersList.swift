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
                    // Yön additive `direction` alanından; yoksa donmuş `side`den.
                    side: formatSide(direction: order.direction, side: order.side),
                    sideColor: resolveDirection(
                        direction: order.direction,
                        side: order.side
                    ).isShort ? Color.brandRed : Color.brandGreen,
                    // HAM sunucu metni: kart kendisi biçimler. Önceden burada
                    // biçimlenip kartta YENİDEN ayrıştırılıyordu; `Decimal(string:)`
                    // binlik virgülde durur → limit $84,409.80 kartta `$84` okunurdu
                    // (ölçüldü 2026-10-08, K6 I-K6-9; TR'de nokta binlik daha da bozar).
                    sizeUsd: order.sizeUsd,
                    marginUsd: order.marginUsd,
                    limitPrice: order.price ?? "",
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
            }
            
            if orderVM.isLoadingMore {
                ProgressView()
                    .tint(Color.rdlKazancCH)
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
                orderVM: orderVM,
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
        // İŞLEV — cancelOrderError SESSİZDİ: iptal fail'inde satır sessizce geri
        // beliriyordu. Mevcut editOrderError sheet'i tek birleşik kaynağa genişler
        // (yeni overlay YOK); copy integrity dilinde. Tek atış error SFX.
        .sheet(
            isPresented: Binding<Bool>(
                get: { orderVM.editOrderError != nil || orderVM.cancelOrderError != nil },
                set: { presented in
                    if !presented {
                        orderVM.editOrderError = nil
                        orderVM.cancelOrderError = nil
                    }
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
                text: (orderVM.editOrderError
                    ?? (orderVM.cancelOrderError != nil
                        ? "Cancel didn't reach the ledger — the order still stands. Try again."
                        : "Unknown Error"))
            )
            .presentationDetents([.height(normalizeHeight(212))])
            .presentationDragIndicator(.visible)
            .onAppear { SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning) }
        }
        // b2 — OrdersList kendi orderVM'ini yükler. CryptoView/Market kendi
        // (refreshed) orderVM'iyle boş-gate kontrolü yapıp OrdersList'i render
        // eder; buradaki ayrı @StateObject hiç refreshOrders çağrılmadığı için
        // orders=[] kalıyor ve pending order varken liste boş görünüyordu.
        // refreshOrders cache-first (OrdersRepository 30s TTL, parent'ın
        // doldurduğu PENDING/MARKET anahtarına HIT → ek network yok) + isRefreshing
        // guard'lı, mode zaten mevcut property ("MARKET").
        .onAppear {
            orderVM.refreshOrders(targetStatus: "PENDING", mode: mode)
        }
    }
}

#Preview {
    OrdersList()
        
        .environmentObject(UserViewModel())
}
