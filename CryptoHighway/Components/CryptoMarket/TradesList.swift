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

    var body: some View {
        let items = positionsVM.closedPositions
        VStack(spacing: 0) {
            ForEach(items) { position in
                    TradesCard(
                        coinName: position.symbol,
                        leverage: position.leverage ?? 1,
                        // Yön additive `direction` alanından; yoksa donmuş `side`den.
                        side: formatSide(direction: position.direction, side: position.side),
                        sideColor: resolveDirection(
                            direction: position.direction,
                            side: position.side
                        ).isShort ? Color.brandRed : Color.brandGreen,
                        sizeUsd: position.sizeUsd,
                        marginUsd: position.marginUsd,
                        pnlUsd: position.pnlUsd,
                        // Authenticity D1 (yasa 1) — gerçek liquidationPrice geçirilir;
                        // yoksa boş string → kart satırı hiç render etmez (sahte '1234' bitti).
                        liquidationPrice: position.liquidationPrice ?? "",
                        entryPrice: position.entryPrice,
                        // KARAR 162 (a)(c): kapanış rolü = DOLUM (`exitPrice`), alan yoksa `closePrice`.
                        // «Entry / Close» · «Filled at» · ENGRAVE bu tek sayıyı basar (SK İŞLEM KAYDI ile aynı).
                        closePrice: position.kapanisFiyati ?? "",
                        closeReason: position.closeReason ?? "",
                        closedAt: position.closedAt ?? "",
                        isActioned: position.actioned,
                        // Dolum dürüstlüğü — kapanışı tetikleyen seviye.
                        // TP kapanışında TP, SL kapanışında SL seviyesi.
                        triggerLevel: position.closeReason == "STOP_LOSS"
                            ? position.stopLossPrice
                            : position.takeProfitPrice
                    )
                    .id(position.id)
                    .onAppear {
                        if let idx = items.firstIndex(where: {
                            $0.id == position.id
                        }), idx >= items.count - 5 {
                            positionsVM.loadMorePositions(
                                targetStatus: "CLOSED",
                                mode: mode
                            )
                        }
                    }
            }
            if positionsVM.isLoadingMore {
                ProgressView()
                    .padding(.top, normalizeHeight(8))
            }
        }
    }
}

#Preview {
    TradesList()
        .environmentObject(PositionsViewModel())
}
