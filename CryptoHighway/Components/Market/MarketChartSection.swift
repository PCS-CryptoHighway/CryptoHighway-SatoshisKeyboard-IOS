//
//  MarketChartSection.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import SwiftUI

struct MarketChartSection: View {
    @EnvironmentObject var marketVM: MarketViewModel
    let selectedSymbol: String
    let selectedTime: String

    var body: some View {
        Group {
            if let error = marketVM.lastError, marketVM.candles.isEmpty {
                ChartErrorView(
                    message: error,
                    onRetry: { startFetching() }
                )
                .frame(height: normalizeHeight(250))
            } else if marketVM.isLoading || marketVM.candles.isEmpty {
                ZStack {
                    Color.clear.frame(height: normalizeHeight(250))
                    ProgressView()
                        .tint(.colorPrimary1)
                }
            } else {
                PriceLineChart(
                    symbol: "\(selectedSymbol)USDT",
                    interval: selectedTime
                )
                .frame(height: normalizeHeight(250))
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(7))
        .task(id: "\(selectedSymbol)|\(selectedTime)") {
            startFetching()
        }
    }

    private func startFetching() {
        marketVM.start(
            symbol: "\(selectedSymbol)USDT",
            interval: selectedTime,
            forceRefresh: true
        )
    }
}
