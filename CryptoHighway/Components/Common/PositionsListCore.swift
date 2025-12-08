//
//  PositionsListCore.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.12.2025.
//

import SwiftUI

struct PositionsListCore: View {
    let items: [Position]
    let isLoading: Bool
    let isLoadingMore: Bool
    var isButtonVisible: Bool
    var mode: String? = "MARKET"
    var onTapPosition: (() -> Void)?
    var onLoadMore: (() -> Void)?
    var onClosePosition: ((Position) -> Void)?
    var onTpSl: ((Position) -> Void)?

    @EnvironmentObject var pricesVM: PricesViewModel

    var body: some View {
        LazyVStack {
            if items.isEmpty && !isLoading {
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
                            onTpSl?(position)
                        },
                        closePosition: {
                            onClosePosition?(position)
                        }
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onTapPosition?()
                    }
                    .onAppear {
                        if index >= items.count - 3 {
                            onLoadMore?()
                        }
                    }
                }
            }

            if isLoadingMore {
                ProgressView()
                    .tint(.colorPrimary1)
                    .padding(.top, normalizeHeight(10))
            }
        }
        .overlay {
            if isLoading {
                ProgressView()
                    .tint(.colorPrimary1)
                    .padding(.top, normalizeHeight(20))
            }
        }
    }
}
