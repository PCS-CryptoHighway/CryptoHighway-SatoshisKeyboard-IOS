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

    var mode: String? = "MARKET"
    var isButtonVisible: Bool = true
    var onTapPosition: (() -> Void)? = nil

    @State private var selectedPosition: Position?
    @State private var takeProfit: String = ""
    @State private var stopLoss: String = ""

    var body: some View {
        PositionsListCore(
            items: positionsVM.openPositions,
            isLoading: positionsVM.isLoadingOpen,
            isLoadingMore: positionsVM.isLoadingMore,
            isButtonVisible: isButtonVisible,
            mode: mode,
            onTapPosition: onTapPosition,
            onLoadMore: {
                positionsVM.loadMorePositions(targetStatus: "OPEN", mode: mode)
            },
            onClosePosition: { position in
                positionsVM.closePosition(id: position.id) {
                    userVM.getUserWallet(forceRefresh: true)
                }
            },
            onTpSl: { position in
                selectedPosition = position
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
        .trackRealTimePositions(positionsVM: positionsVM)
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
        .environmentObject(PositionsViewModel())
        .environmentObject(UserViewModel())
}

struct RealTimeTrackingModifier: ViewModifier {
    @ObservedObject var positionsVM: PositionsViewModel

    func body(content: Content) -> some View {
        content
            .onDisappear {
                RealTimeCenter.shared.service.updatePnlPositions([])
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
                    // If already connected, statePublisher won't emit .connected again,
                    // so we manually re-subscribe (e.g. after returning from Unity window).
                    if RealTimeCenter.shared.service.statePublisher.value == .connected {
                        let ids = positionsVM.openPositions.map(\.id)
                        RealTimeCenter.shared.subscribePnl(positionIds: ids)
                    }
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
        positionsVM: PositionsViewModel
    ) -> some View {
        self.modifier(
            RealTimeTrackingModifier(
                positionsVM: positionsVM
            )
        )
    }
}
