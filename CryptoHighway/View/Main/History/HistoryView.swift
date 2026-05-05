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
    @EnvironmentObject var authVM: AuthViewModel
    @AppStorage("app_language") var currentLanguage: String = "en"

    // Plan §15.4 — LFA-only launch'ta trading-pair concepts (Limit / Recurring /
    // Transfers) gated. 4-tab picker'ı tek bir "Marketplace History" başlığına
    // sadeleştirildi; post-launch trading açılınca picker geri eklenir.
    // Eski items array dead-icon ("") + non-functional filter'larla bug'lı idi.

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

            // 2026-05-02 — LFALaser görsel diliyle hizalandı: starfield
            // backdrop + monospaced HUD title strip.
            VStack(spacing: 0) {
                Spacer().frame(height: normalizeHeight(60))
                StarfieldBackdrop(
                    starCount: 36,
                    height: normalizeHeight(220),
                    accent: Color(hex: "2DD4A8")
                )
                .allowsHitTesting(false)
                Spacer()
            }
            .ignoresSafeArea(edges: .horizontal)

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                // HUD title strip (LFALaser dilinde)
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: normalize(13), weight: .bold))
                        .foregroundStyle(Color(hex: "2DD4A8"))
                    Text("◇  MARKETPLACE HISTORY  ◇")
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(Color(hex: "2DD4A8"))
                        .tracking(2.5)
                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))
                .padding(.bottom, normalizeHeight(8))

                if tradeVM.trades.isEmpty {
                    emptyState
                } else {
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
                }

                Spacer()
            }
        }
        .onAppear {
            tradeVM.loadFirstPage()
        }
        .pageTitle("History")
    }

    /// Plan §15.4 — LFA-only launch trade gated; History boş olur.
    /// Reviewer ve user için friendly empty state + Marketplace CTA.
    private var emptyState: some View {
        VStack(spacing: normalizeHeight(14)) {
            Spacer()

            Image(systemName: "tray")
                .font(.system(size: normalize(40), weight: .light))
                .foregroundStyle(.colorTextDark.opacity(0.35))

            Text("No marketplace activity yet")
                .font(.inter(normalize(15), weight: .semibold))
                .foregroundStyle(.colorTextDark.opacity(0.75))

            Text("Trades you complete in the Terminal marketplace appear here.")
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.45))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(40))

            Button {
                hapticFeedback()
                router.selectedBottomTab = .main
                router.activeTab = .main
            } label: {
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: normalize(13), weight: .semibold))
                    Text("Open Marketplace")
                        .font(.inter(normalize(13), weight: .black))
                        .tracking(1)
                }
                .foregroundStyle(.colorBackgroundDark)
                .padding(.horizontal, normalizeWidth(18))
                .padding(.vertical, normalizeHeight(10))
                .background(
                    Capsule()
                        .fill(Color(hex: "2DD4A8"))
                )
            }
            .buttonStyle(LFAPressStyle())
            .padding(.top, normalizeHeight(4))

            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity)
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
