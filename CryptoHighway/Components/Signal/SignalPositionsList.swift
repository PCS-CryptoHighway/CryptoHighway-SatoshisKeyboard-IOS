//
//  SignalPositionsList.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.12.2025.
//

import SwiftUI

struct SignalPositionsList: View {
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var pricesVM: PricesViewModel
    @State private var selectedPosition: Position?
    var mode: String? = "MARKET"
    var isButtonVisible: Bool = false
    var onTapPosition: (() -> Void)? = nil
    var body: some View {
        let items = signalVM.positions
        LazyVStack {
            if items.isEmpty && !signalVM.isPositionsLoading {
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
                        isButtonVisible: isButtonVisible
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onTapPosition?()
                    }
                }
            }
        }
        .overlay {
            if signalVM.isPositionsLoading {
                ProgressView()
                    .tint(.colorPrimary1)
                    .padding(
                        .top,
                        normalizeHeight(20)
                    )
            }
        }
        .trackRealTimeSignalPositions(signalVM: signalVM, pricesVM: pricesVM)
    }
}

struct SignalRealTimeTrackingModifier: ViewModifier {
    @ObservedObject var signalVM: SignalViewModel
    @ObservedObject var pricesVM: PricesViewModel

    func body(content: Content) -> some View {
        content
            .onDisappear {
                RealTimeCenter.shared.service.updatePnlPositions([])
            }
            .onChange(of: signalVM.positions.map(\.symbol)) { _, syms in
                Task { @MainActor in
                    pricesVM.startTracking(symbols: Set(syms))
                }
            }
            .onChange(
                of: signalVM.positions.map(\.id),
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
                        let ids = signalVM.positions.map(\.id)
                        RealTimeCenter.shared.subscribePnl(positionIds: ids)
                    }
                }
            )
            .onReceive(
                RealTimeCenter.shared.service.pnlUpdates
                    .receive(on: DispatchQueue.main),
                perform: { upd in
                    signalVM.applyPnL(update: upd)
                }
            )
    }
}

extension View {
    func trackRealTimeSignalPositions(
        signalVM: SignalViewModel,
        pricesVM: PricesViewModel
    ) -> some View {
        self.modifier(
            SignalRealTimeTrackingModifier(
                signalVM: signalVM,
                pricesVM: pricesVM
            )
        )
    }
}
