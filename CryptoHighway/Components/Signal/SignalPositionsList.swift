//
//  SignalPositionsList.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.12.2025.
//

import SwiftUI

struct SignalPositionsList: View {
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var pricesVM: PricesViewModel

    var mode: String? = "MARKET"
    var onTapPosition: (() -> Void)? = nil

    var body: some View {
        let items = positionsVM.openSignalPositions
        PositionsListCore(
            items: items,
            isLoading: positionsVM.isLoadingOpen,
            isLoadingMore: positionsVM.isLoadingMore,
            isButtonVisible: false,
            mode: mode,
            onTapPosition: onTapPosition,
            onLoadMore: {
                positionsVM.loadMorePositions(targetStatus: "OPEN", mode: mode)
            },
            onClosePosition: nil,
            onTpSl: nil
        )
        .trackRealTimePositions(positionsVM: positionsVM, pricesVM: pricesVM)
    }
}
