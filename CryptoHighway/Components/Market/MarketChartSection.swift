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
            if let error = binanceVM.lastError, binanceVM.candles.isEmpty {
                ChartErrorView(
                    message: error,
                    onRetry: { startFetching() }
                )
                .frame(height: normalizeHeight(250))
            } else if binanceVM.isLoading || binanceVM.candles.isEmpty {
                ZStack {
                    Color.clear.frame(height: normalizeHeight(250))
                    ProgressView()
                        .tint(.colorPrimary1)
                }
            } else {
                PriceLineChart(
                    symbol: "\(selectedSymbol)USDT",
                    interval: selectedTime,
                    backfillLimit: 100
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
        // Eğer zaten doğru sembolü çekiyorsa durdurup tekrar başlatmak
        // yerine VM içinde kontrol edebilirsin ama garanti olsun diye:
        binanceVM.start(
            symbol: "\(selectedSymbol)USDT",
            interval: selectedTime,
            backfillLimit: 100,
            forceRefresh: true  // İlk açılışta temiz başlasın
        )
    }
}
