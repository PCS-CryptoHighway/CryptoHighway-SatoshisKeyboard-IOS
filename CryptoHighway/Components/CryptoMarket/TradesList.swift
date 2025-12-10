//
//  TradesList.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.11.2025.
//

import SwiftUI

struct TradesList: View {
    @EnvironmentObject var positionsVM: PositionsViewModel
    var mode: String? = "MARKET"

    private func getSideLabel(for position: Position) -> String {
        if position.side == "LONG" {
            if position.leverage == 1 {
                return "SPOT"
            } else {
                return "BULL"
            }
        } else {
            return "BEAR"
        }
    }

    private func getLeverageLabel(for position: Position) -> String {
        if position.side == "LONG" {
            if position.leverage == 1 {
                return "HOLD"
            } else {
                return "\(position.leverage)X"
            }
        } else {
            return "\(position.leverage)X"
        }
    }

    var body: some View {
        let items = positionsVM.closedPositions
        LazyVStack {
            if items.isEmpty && !positionsVM.isLoadingClosed {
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
                        leverage: getLeverageLabel(for: position),
                        side: getSideLabel(for: position),
                        sideColor: position.side == "LONG"
                            ? .colorPrimary1 : .colorError,
                        sizeUsd: position.sizeUsd,
                        marginUsd: position.marginUsd,
                        pnlUsd: position.pnlUsd,
                        entryPrice: position.entryPrice,
                        closePrice: position.closePrice ?? "",
                        closeReason: position.closeReason ?? "",
                        closedAt: position.closedAt ?? "",
                        isActioned: position.actioned
                    )
                    .onAppear {
                        if let idx = items.firstIndex(where: {
                            $0.id == position.id
                        }), idx >= items.count - 3 {
                            positionsVM.loadMorePositions(
                                targetStatus: "CLOSED",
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
            if positionsVM.isLoadingClosed {
                ProgressView()
                    .tint(.colorPrimary1)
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
        .environmentObject(PositionsViewModel())
}
