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

    private func getSideLabel(for position: Position) -> String {
        if position.side == "LONG" {
            if position.leverage == 1 {
                return "HOLD"
            }else{
                return "BULL"
            }
        }else {
            return "BEAR"
        }
    }
    
    private func getLeverageLabel(for position: Position) -> String {
        if position.side == "LONG" {
            if position.leverage == 1 {
                return "SPOT"
            }else{
              return "\(position.leverage)X"
            }
        }else{
            return "\(position.leverage)X"
        }
    }

    var body: some View {
        VStack {
            if items.isEmpty && !isLoading {
                EmptyPositionsView()
            } else {
                ForEach(Array(zip(items.indices, items)), id: \.1.id) {
                    index,
                    position in
                    let p = pricesVM.price(of: position.symbol) ?? 0

                    PositionsCard(
                        coinName: position.symbol,
                        leverage: getLeverageLabel(for: position),
                        side: getSideLabel(for: position),
                        sideColor: position.side == "LONG"
                            ? .colorPrimary1 : .colorError,
                        sizeUsd: position.sizeUsd,
                        marginUsd: position.marginUsd,
                        pnlUsd: position.pnlUsd,
                        entryPrice: position.entryPrice,
                        currentPrice: formattedPrice(p),
                        liquidationPrice: position.liquidationPrice,
                        isButtonVisible: isButtonVisible,
                        isActioned: position.actioned,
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
