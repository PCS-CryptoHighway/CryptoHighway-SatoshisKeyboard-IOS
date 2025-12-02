//
//  PositionsList.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 31.10.2025.
//

import SwiftUI

struct PositionsList: View {
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var pricesVM: PricesViewModel
    @State private var selectedPosition: Position?
    @State private var takeProfit: String = ""
    @State private var stopLoss: String = ""
    var mode: String? = "CRYPTO_MARKET"
    var body: some View {
        let items = positionsVM.openPositions
        LazyVStack {
            if items.isEmpty && !positionsVM.isLoadingOpen
            {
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
                Text("No Available Data")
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
                ForEach(items) { position in
                    let p = pricesVM.price(of: position.symbol) ?? 0
                    PositionsCard(
                        coinName: position.symbol,
                        leverage: position.leverage,
                        side: position.side == "LONG" ? "Bull" : "Bear",
                        sideColor: position.side == "LONG" ? .colorPrimary1 : .colorError,
                        sizeUsd: position.sizeUsd,
                        marginUsd: position.marginUsd,
                        pnlUsd: position.pnlUsd,
                        entryPrice: position.entryPrice,
                        currentPrice: formattedPrice(p),
                        tpSl: {
                            selectedPosition = position
                        },
                        closePosition: {
                            positionsVM.closePosition(id: position.id) {
                                // Cache invalidation ViewModel'de yapılıyor, forceRefresh ile fresh data çek
                                positionsVM.refreshPositions(targetStatus: "OPEN", mode: mode, forceRefresh: true)
                                userVM.getUserWallet(forceRefresh: true)
                            }
                        }
                    )
                    .onAppear {
                        DispatchQueue.main.async{
                            if let idx = items.firstIndex(where: {
                                $0.id == position.id
                            }), idx >= items.count - 3 {
                                positionsVM.loadMorePositions(targetStatus: "OPEN", mode: mode)
                            }
                        }
                    }
                }
            }
            if positionsVM.isLoadingMore {
                ProgressView()
                    .tint(.colorPrimary2)
                    .padding(.top, normalizeHeight(10))
            }
        }
        .overlay {
            if positionsVM.isLoadingOpen {
                ProgressView()
                    .tint(.colorPrimary2)
                    .padding(
                        .top,
                        normalizeHeight(20)
                    )
            }
        }
        .onDisappear {
//            pricesVM.stopTracking(symbols: Set(items.map(\.symbol)))
            RealTimeCenter.shared.service.updatePnlPositions([])
        }
        .onChange(of: items.map(\.symbol)) { _, syms in
            pricesVM.startTracking(symbols: Set(syms))
        }
        .onChange(
            of: items.map(\.id),
            { _, ids in
                RealTimeCenter.shared.service.updatePnlPositions(ids)
            }
        )
        .onAppear {
            DispatchQueue.main.async {
                RealTimeCenter.shared.connect()
            }
        }
        .onReceive(
            RealTimeCenter.shared.service.statePublisher.receive(
                on: DispatchQueue.main
            ),
            perform: { state in
                if case .connected = state {
                    let ids = positionsVM.positions.map(\.id)
                    RealTimeCenter.shared.subscribePnl(positionIds: ids)
                }
            }
        )
        .onReceive(
            RealTimeCenter.shared.service.pnlUpdates
                .receive(on: DispatchQueue.main),
            perform: { upd in
                positionsVM.applyPnL(update: upd)
            }
        )
        .onChange(
            of: positionsVM.addPositionError,
            { _, err in
                if err != nil {
                    selectedPosition = nil
                }
            }
        )
        .sheet(item: $selectedPosition) {
            takeProfit = ""
            stopLoss = ""
        } content: { order in
            TpSlPosition(
                selectedPosition: $selectedPosition,
                takeProfit: $takeProfit,
                stopLoss: $stopLoss,
                cancelAction: {
                    selectedPosition = nil
                    takeProfit = ""
                    stopLoss = ""
                }
            )
        }
        .sheet(
            isPresented: Binding<Bool>(
                get: { positionsVM.addPositionError != nil },
                set: { presented in
                    if !presented { positionsVM.addPositionError = nil }
                }
            ),
            onDismiss: {
                takeProfit = ""
                stopLoss = ""
                selectedPosition = nil
            }
        ) {
            Image_TextSheet(
                imageName: "error",
                text: (positionsVM.addPositionError ?? "Unknown Error")
            )
            .presentationDetents([.height(normalizeHeight(212))])
            .presentationDragIndicator(.visible)
        }
    }
}

#Preview {
    PositionsList()
        .environmentObject(PricesViewModel())
        .environmentObject(PositionsViewModel())
        .environmentObject(UserViewModel())
}
