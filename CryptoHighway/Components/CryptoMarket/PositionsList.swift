//
//  PositionsList.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 31.10.2025.
//

import SwiftUI

struct PositionsList: View {
    @EnvironmentObject var positionsVM: PositionsViewModel
    @StateObject private var pricesVM = PricesViewModel()
    @State private var selectedPosition: Position?
    @State private var takeProfit: String = ""
    @State private var stopLoss: String = ""
    var body: some View {
        let items = positionsVM.positions
        LazyVStack {
            if positionsVM.isRefreshing {
                ProgressView()
                    .tint(.colorPrimary2)
                    .padding(.top, normalizeHeight(10))
            } else if items.isEmpty {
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
                    let p = pricesVM.price(of: position.symbol) ?? 0
                    PositionsCard(
                        coinName: position.symbol,
                        leverage: position.leverage,
                        side: position.side,
                        sizeUsd: position.sizeUsd,
                        marginUsd: position.marginUsd,
                        pnlUsd: position.pnlUsd,
                        entryPrice: position.entryPrice,
                        currentPrice: formattedPrice(p),
                        tpSl: {
                            selectedPosition = position
                        },
                        closePosition: {
                            positionsVM.closePosition(id: position.id) {
                                positionsVM.refreshPositions()
                            }
                        }
                    )
                    .onAppear {
                        if let idx = items.firstIndex(where: {
                            $0.id == position.id
                        }), idx >= items.count - 3 {
                            positionsVM.loadMorePositions(targetStatus: "OPEN")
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
        .onChange(of: items.map(\.symbol)) { _, syms in
            pricesVM.startTracking(symbols: Set(syms))
        }
        .onChange(
            of: positionsVM.addPositionError,
            { _, err in
                if err != nil {
                    selectedPosition = nil
                }
            }
        )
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
            .environmentObject(positionsVM)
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
}
