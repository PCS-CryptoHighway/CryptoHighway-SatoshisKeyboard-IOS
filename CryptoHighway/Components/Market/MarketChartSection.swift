//
//  MarketChartSection.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import SwiftUI

struct MarketChartSection: View {
    @EnvironmentObject var binanceVM: BinanceViewModel
    let selectedSymbol: String
    let selectedTime: String
    var body: some View {
        Group {
            if binanceVM.isLoading && binanceVM.candles.isEmpty {
                ZStack {
                    Color.clear.frame(height: normalizeHeight(250))
                    ProgressView()
                        .tint(.colorPrimary1)
                }
            } else if !binanceVM.candles.isEmpty {
                PriceLineChart(
                    symbol: "\(selectedSymbol)USDT",
                    interval: selectedTime,
                    backfillLimit: 100
                )
                .frame(height: normalizeHeight(250))
            } else {
                ChartErrorView(
                    message: binanceVM.lastError
                        ?? "Connection Error",
                    onRetry: {
                        binanceVM.stop()
                        Task {
                            try? await Task.sleep(
                                nanoseconds: 200_000_000
                            )
                            binanceVM.start(
                                symbol: "\(selectedSymbol)USDT",
                                interval: selectedTime,
                                backfillLimit: 100,
                                forceRefresh: true
                            )
                        }
                    }
                )
                .frame(height: normalizeHeight(250))
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(7))
    }
}
