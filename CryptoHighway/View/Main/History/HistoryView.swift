//
//  HistoryView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.02.2026.
//

import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var tradeVM: TradeViewModel
    @AppStorage("app_language") var currentLanguage: String = "en"
    @State private var selection: Int = 0
    let items = [
        ("flash", "Swap"),
        ("notification", "Limit"),
        ("update_left", "Recurring"),
        ("", "Transfers"),
    ]

    var groupedTrades: [(dateString: String, trades: [TradeHistoryData])] {
        let grouped = Dictionary(grouping: tradeVM.trades) { trade -> Date in
            let date = trade.dateObject ?? Date()
            return Calendar.current.startOfDay(for: date)
        }

        //Yeniden eskiye
        let sortedKeys = grouped.keys.sorted(by: >)

        return sortedKeys.map { date in
            let formatter = DateFormatter()
            formatter.dateFormat = "dd MMMM yyyy"
            formatter.locale = Locale(identifier: currentLanguage)

            return (
                dateString: formatter.string(from: date),
                trades: grouped[date] ?? []
            )
        }
    }

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "History") {
                    router.pop()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))

                StrokeImageTextPicker(selection: $selection, items: items)
                    .padding(.top, normalizeHeight(22))

                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(.colorTextDark.opacity(0.05))
                    .padding(.vertical, normalizeHeight(12))

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(16), pinnedViews: []) {

                        ForEach(groupedTrades, id: \.dateString) { section in

                            Section {
                                ForEach(section.trades, id: \.id) { trade in
                                    let isSeller =
                                        trade.role.lowercased() == "seller"

                                    let finalBaseName =
                                        isSeller
                                        ? trade.quoteItemName
                                        : trade.baseItemName
                                    let finalQuoteName =
                                        isSeller
                                        ? trade.baseItemName
                                        : trade.quoteItemName

                                    let finalBaseImage =
                                        isSeller
                                        ? trade.quoteItemImageUrl
                                        : trade.baseItemImageUrl
                                    let finalQuoteImage =
                                        isSeller
                                        ? trade.baseItemImageUrl
                                        : trade.quoteItemImageUrl

                                    HistoryCard(
                                        iconName: "flash",
                                        title: "Swap",
                                        date: formatTime(trade.executedAt),
                                        baseImage: finalBaseImage,
                                        quoteImage: finalQuoteImage,
                                        baseItemName: finalBaseName,
                                        quoteItemName: finalQuoteName,
                                        quantity: trade.quantity,
                                        price: trade.price,
                                        totalAmount: trade.totalAmount
                                    )
                                    .padding(.horizontal, normalizeWidth(16))
                                    .padding(.bottom, normalizeHeight(8))
                                    .onTapGesture {
                                        hapticFeedback()
                                        let params = HistoryDetailParams(baseName: finalBaseName, baseImage: finalBaseImage, quoteName: finalQuoteName, quoteImage: finalQuoteImage, totalAmount: trade.totalAmount, price: trade.price, quantity: "\(trade.quantity)", date: formatTime(trade.executedAt))
                                        router.pushHistoryDetailView(params: params)
                                    }
                                    .onAppear {
                                        if trade.id == tradeVM.trades.last?.id {
                                            tradeVM.loadMore()
                                        }
                                    }
                                }
                            } header: {
                                HStack {
                                    Text(section.dateString)
                                        .font(
                                            .inter(
                                                normalize(13),
                                                weight: .semibold
                                            )
                                        )
                                        .foregroundStyle(
                                            .colorTextDark
                                        )
                                    Spacer()
                                }
                                .padding(.horizontal, normalizeWidth(16))
                                .padding(.vertical, normalizeHeight(8))
                            }
                        }
                        if tradeVM.isLoadingMore {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .padding(.bottom, normalizeHeight(70))
                }
                .refreshable {
                    tradeVM.loadFirstPage()
                }

                Spacer()
            }
        }
        .onAppear {
            tradeVM.loadFirstPage()
        }
    }

    func formatTime(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [
            .withInternetDateTime, .withFractionalSeconds,
        ]
        if let date = formatter.date(from: dateString) {
            let timeFormatter = DateFormatter()
            timeFormatter.locale = Locale(identifier: currentLanguage)
            timeFormatter.dateFormat = "dd MMMM yyyy, HH:mm"
            return timeFormatter.string(from: date)
        }
        return ""
    }
}

#Preview {
    HistoryView()
        .environmentObject(TradeViewModel())
}
