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
    var isButtonVisible: Bool = true
    var onTapPosition: (() -> Void)? = nil
    var body: some View {
        let items = positionsVM.openPositions
        LazyVStack {
            if items.isEmpty && !positionsVM.isLoadingOpen {
                EmptyPositionsView()
            } else {
                ForEach(Array(items.enumerated()), id: \.offset) {
                    index,
                    position in
                    let p = pricesVM.price(of: position.symbol) ?? 0
                    PositionsCard(
                        coinName: position.symbol,
                        leverage: position.leverage,
                        side: position.side == "LONG" ? "BULL" : "BEAR",
                        sideColor: position.side == "LONG"
                            ? .colorPrimary1 : .colorError,
                        sizeUsd: position.sizeUsd,
                        marginUsd: position.marginUsd,
                        pnlUsd: position.pnlUsd,
                        entryPrice: position.entryPrice,
                        currentPrice: formattedPrice(p),
                        liquidationPrice: position.liquidationPrice,
                        isButtonVisible: isButtonVisible,
                        tpSl: {
                            selectedPosition = position
                        },
                        closePosition: {
                            positionsVM.closePosition(id: position.id) {
                                positionsVM.refreshPositions(
                                    targetStatus: "OPEN",
                                    mode: mode,
                                    forceRefresh: true
                                )
                                userVM.getUserWallet(forceRefresh: true)
                            }
                        }
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onTapPosition?()
                    }
                    .onAppear {
                        if index >= items.count - 3 {
                            positionsVM.loadMorePositions(
                                targetStatus: "OPEN",
                                mode: mode
                            )
                        }
                    }
                }
            }
            if positionsVM.isLoadingMore {
                ProgressView()
                    .tint(.colorPrimary1)
                    .padding(.top, normalizeHeight(10))
            }
        }
        .overlay {
            if positionsVM.isLoadingOpen {
                ProgressView()
                    .tint(.colorPrimary1)
                    .padding(
                        .top,
                        normalizeHeight(20)
                    )
            }
        }
        .onChange(
            of: positionsVM.addPositionError,
            { _, err in
                if err != nil {
                    selectedPosition = nil
                }
            }
        )
        .trackRealTimePositions(positionsVM: positionsVM, pricesVM: pricesVM)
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

struct RealTimeTrackingModifier: ViewModifier {
    @ObservedObject var positionsVM: PositionsViewModel
    @ObservedObject var pricesVM: PricesViewModel

    func body(content: Content) -> some View {
        content
            .onDisappear {
                RealTimeCenter.shared.service.updatePnlPositions([])
            }
            .onChange(of: positionsVM.openPositions.map(\.symbol)) { _, syms in
                Task { @MainActor in
                    pricesVM.startTracking(symbols: Set(syms))
                }
            }
            .onChange(
                of: positionsVM.openPositions.map(\.id),
                { _, ids in
                    RealTimeCenter.shared.service.updatePnlPositions(ids)
                }
            )
            .onAppear {
                Task { @MainActor in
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
    }
}

// Kullanımı kolaylaştırmak için extension
extension View {
    func trackRealTimePositions(
        positionsVM: PositionsViewModel,
        pricesVM: PricesViewModel
    ) -> some View {
        self.modifier(
            RealTimeTrackingModifier(
                positionsVM: positionsVM,
                pricesVM: pricesVM
            )
        )
    }
}
