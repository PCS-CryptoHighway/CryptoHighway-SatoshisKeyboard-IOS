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
    @EnvironmentObject var authVM: AuthViewModel
    @State private var selectedPeriod: Int = 0
    var periodOptions = [("", "All Time"), ("", "24H"), ("", "7D"), ("", "1M")]
    @State private var selectedPositionOption: Int = 0
    var positionOptions = [("", "All"), ("", "Open"), ("", "Closed")]
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    var body: some View {
        ZStack(alignment: .top) {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(alignment: .leading, spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                StrokeImageTextPicker(
                    selection: $selectedPeriod,
                    items: periodOptions
                )
                .padding(.top, normalizeHeight(20))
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
                        bgColor: .brandTunes500,
                        textColor: .brandTunes950,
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

            // Plan §60 PASS 6 — Apple-safe inline disclaimer footer
            TradingDisclaimerFooter()
        }
        .preference(key: TabBarHiddenKey.self, value: true)
        // Plan §60 — Pro tab post-launch açıldığında otomatik çalışır
        .pageTitle("PnL Analysis")
    }
}

#Preview {
    PnlAnalysisView()
        .environmentObject(PnlStatsViewModel())
}
