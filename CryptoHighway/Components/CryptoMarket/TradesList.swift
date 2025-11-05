//
//  TradesList.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.11.2025.
//

import SwiftUI

struct TradesList: View {
    @EnvironmentObject var positionsVM: PositionsViewModel
    var body: some View {
        let items = positionsVM.positions
            .filter { $0.status == "CLOSED" }
        LazyVStack {
            if items.isEmpty && !positionsVM.isRefreshing
                && !positionsVM.isLoadingGetPositions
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
                    TradesCard(
                        coinName: position.symbol,
                        leverage: position.leverage,
                        side: position.side,
                        sizeUsd: position.sizeUsd,
                        marginUsd: position.marginUsd,
                        pnlUsd: position.pnlUsd,
                        entryPrice: position.entryPrice,
                        closePrice: position.closePrice ?? "",
                        closeReason: position.closeReason ?? "",
                        closedAt: position.closedAt ?? ""
                    )
                    .onAppear {
                        if let idx = items.firstIndex(where: {
                            $0.id == position.id
                        }), idx >= items.count - 3 {
                            positionsVM.loadMorePositions(
                                targetStatus: "CLOSED"
                            )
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
            if positionsVM.isRefreshing {
                ProgressView()
                    .tint(.colorPrimary2)
                    .padding(
                        .top,
                        normalizeHeight(20)
                    )
            }
        }
    }
}

#Preview {
    TradesList()
}
