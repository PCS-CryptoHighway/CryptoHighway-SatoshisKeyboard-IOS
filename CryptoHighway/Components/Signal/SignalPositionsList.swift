//
//  SignalPositionsList.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.12.2025.
//

import SwiftUI

struct SignalPositionsList: View {
    @EnvironmentObject var signalVM: SignalViewModel

    var onTapPosition: (() -> Void)? = nil

    @State private var isActive = false

    var body: some View {
        let items = signalVM.signalPositions
        PositionsListCore(
            items: items,
            isLoading: signalVM.isPositionsLoading,
            isLoadingMore: false,
            isButtonVisible: false,
            mode: "MARKET",
            onTapPosition: onTapPosition,
            onLoadMore: nil,
            onClosePosition: nil,
            onTpSl: nil
        )
        .onAppear {
            isActive = true
            Task { @MainActor in
                RealTimeCenter.shared.connect()
                let ids = signalVM.signalPositions.map(\.id)
                if !ids.isEmpty {
                    RealTimeCenter.shared.subscribePnl(positionIds: ids)
                }
            }
        }
        .onDisappear {
            isActive = false
        }
        .onChange(of: signalVM.signalPositions.map(\.id)) { _, ids in
            guard isActive, !ids.isEmpty else { return }
            RealTimeCenter.shared.subscribePnl(positionIds: ids)
        }
        .onReceive(
            RealTimeCenter.shared.service.pnlUpdates
                .receive(on: DispatchQueue.main)
        ) { upd in
            guard isActive else { return }
            signalVM.applyPnL(update: upd)
        }
    }
}
