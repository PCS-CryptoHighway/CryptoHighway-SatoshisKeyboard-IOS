//
//  PositionsListCore.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.12.2025.
//

import SwiftUI

struct PositionsListCore: View {
    @EnvironmentObject var lfaVM: LFAViewModel

    let items: [Position]
    let isLoading: Bool
    let isLoadingMore: Bool
    var isButtonVisible: Bool
    var mode: String? = "MARKET"
    var onTapPosition: (() -> Void)?
    var onLoadMore: (() -> Void)?
    var onClosePosition: ((Position) -> Void)?
    var onTpSl: ((Position) -> Void)?

    var body: some View {
        VStack {
            ForEach(Array(zip(items.indices, items)), id: \.1.id) {
                index,
                position in

                PositionsCard(
                    coinName: position.symbol,
                    leverage: position.leverage ?? 1,
                    // Plan §60 — formatSide unified UI text "Long"/"Short"
                    side: formatSide(position.side),
                    sideColor: isLongSide(position.side)
                        ? .colorPrimary1 : .colorError,
                    keyboardLabel: lfaVM.highestTierEquippedCryptoLabel,
                    sizeUsd: position.sizeUsd,
                    marginUsd: position.marginUsd,
                    pnlUsd: position.pnlUsd,
                    entryPrice: position.entryPrice,
                    liquidationPrice: position.liquidationPrice ?? "",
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

            if isLoadingMore {
                ProgressView()
                    .padding(.top, normalizeHeight(10))
            }
        }
        .overlay {
            if isLoading {
                ProgressView()
                    .padding(.top, normalizeHeight(20))
            }
        }
        .onAppear {
            // 2026-05-03 — Pozisyon kartında klavye label'ı için equipped
            // items gerekiyor. CryptoMarketEquipSection açılmadan önce de
            // dolu olmalı diye defansif fetch (idempotent — ikinci çağrı
            // overwrite eder, kayıp yok).
            // 2026-05-11 — Doğru kaynak `badgeSlots` (V3). cryptoEquippedItems
            // ayrı bir endpoint; keyboard label artık badgeSlot(forSlot: 3)
            // üzerinden hesaplanıyor.
            if lfaVM.badgeSlots.isEmpty {
                lfaVM.fetchAllBadgeSlots()
            }
            if lfaVM.cryptoEquippedItems.isEmpty {
                lfaVM.fetchCryptoEquippedItems()
            }
        }
    }
}
