//
//  PnlAnalysisView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.02.2026.
//

import SwiftUI

struct PnlAnalysisView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var pnlStatsVM: PnlStatsViewModel
    @State private var selectedPeriod: Int = 0
    var periodOptions = [("", "All Time"), ("", "24H"), ("", "7D"), ("", "1M")]
    @State private var selectedPositionOption: Int = 0
    var positionOptions = [("", "All"), ("", "Open"), ("", "Closed")]
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                Arrow_Header(title: "PnL Analysis") {
                    router.pop()
                }

                StrokeImageTextPicker(
                    selection: $selectedPeriod,
                    items: periodOptions
                )
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(22))

                if let analysis = pnlStatsVM.pnlAnalysis {
                    LazyVGrid(columns: columns, spacing: normalizeHeight(12)) {
                        PnlInfoCard(
                            title: "Balance",
                            value: "\(formatToShortNumber(analysis.data.balance.value))",
                            description:
                                "\(formatToShortNumber(analysis.data.balance.goldValue)) GOLD"
                        )
                        PnlInfoCard(
                            title: "Total PnL",
                            value: "\(formatToShortNumber(analysis.data.totalPnl.value))",
                            description: "\(analysisFormatPnl(analysis.data.totalPnl.percentage))"
                        )
                        PnlInfoCard(
                            title: "Unrealized PnL",
                            value: "\(formatToShortNumber(analysis.data.unrealizedPnl.value))",
                            description:
                                "\(analysisFormatPnl(analysis.data.unrealizedPnl.percentage))"
                        )
                        PnlInfoCard(
                            title: "Realized PnL",
                            value: "\(formatToShortNumber(analysis.data.realizedPnl.value))",
                            description:
                                "\(analysisFormatPnl(analysis.data.realizedPnl.percentage))"
                        )
                    }
                } else if pnlStatsVM.isLoadingPnlAnalysis {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(24))
                }

//                StrokeImageTextPicker(
//                    selection: $selectedPositionOption,
//                    items: positionOptions
//                )
//                .padding(.top, normalizeHeight(34))
//                .padding(.bottom, normalizeHeight(26))
//
//                HStack(spacing: normalizeWidth(32)) {
//                    Text("Tokens")
//                        .font(.inter(normalize(11), weight: .light))
//                        .foregroundStyle(.colorTextDark.opacity(0.4))
//
//                    Spacer()
//
//                    Text("Balance")
//                        .font(.inter(normalize(11), weight: .light))
//                        .foregroundStyle(.colorTextDark.opacity(0.4))
//
//                    Text("Total PnL")
//                        .font(.inter(normalize(11), weight: .light))
//                        .foregroundStyle(.colorTextDark.opacity(0.4))
//                }
//                .padding(.horizontal, normalizeWidth(16))
//
//                ScrollView(showsIndicators: false) {
//                    LazyVStack(spacing: normalizeHeight(8)) {
//                        ForEach(1..<10) { _ in
//                            PositionInfoCard()
//                        }
//                    }
//                }
//                .padding(.top, normalizeHeight(12))

                Spacer()
            }
            .safeAreaInset(
                edge: .bottom,
                content: {
                    CustomButton(
                        title: "Share",
                        bgColor: Color(hex: "#00FFE6"),
                        textColor: Color(hex: "#002420"),
                        cornerRadius: normalize(12)
                    ) {
                        //Share Action
                    }
                }
            )
            .padding(.horizontal, normalizeWidth(16))
            .onAppear {
                pnlStatsVM.getPnlAnalysis()
            }
        }
        .preference(key: TabBarHiddenKey.self, value: true)
    }
}

#Preview {
    PnlAnalysisView()
        .environmentObject(PnlStatsViewModel())
}
