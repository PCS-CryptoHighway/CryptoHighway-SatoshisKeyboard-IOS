//
//  SignalView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct Signal: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var lfaStore: LFAStore
    var pageName: String = "Signal"
    let onOpenMarket: () -> Void

    init(pageName: String = "Signal", onOpenMarket: @escaping () -> Void = {}) {
        self.pageName = pageName
        self.onOpenMarket = onOpenMarket
    }

    @State private var applySignalSheet: Bool = false
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorTabBar
                    .ignoresSafeArea()

                VStack(spacing: 0) {

                    scrollContent(geo: geo)

                }
                .padding(.horizontal, normalizeWidth(16))
            }
            .listenToLiveEquity(using: userVM)
            .refreshable {
                refreshView()
            }
            .onAppear(perform: setupView)
            .sheet(isPresented: $applySignalSheet) {
                ApplySignalSheet(
                    onExecute: {
                        signalVM.applySignal {
                            applySignalSheet = false
                        }
                        applySignalSheet = false
                    },
                    onCancel: {
                        applySignalSheet = false
                    }
                )
            }
        }
    }
}

#Preview {
    Signal()
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(PositionsViewModel())
        .environmentObject(PositionsViewModel())
        .environmentObject(LFAStore())
        .environmentObject(AuthViewModel())
        .environmentObject(RealTimeViewModel())
}

extension Signal {
    private func scrollContent(geo: GeometryProxy) -> some View {
        ScrollView(showsIndicators: false) {
            if let signal = signalVM.signalData {
                let rows: [TruePositionRow] = signal.assets.map {
                    asset in
                    let percentageText = "%\(asset.percentage)"
                    let label: String
                    if asset.symbol.uppercased() == "USDT" {
                        label = "$ CASH"
                    } else {
                        label = "Spot \(asset.symbol)"
                    }

                    return TruePositionRow(
                        percentage: percentageText,
                        label: label
                    )
                }

                TruePositionCard(
                    positionName: signal.truePositionLabel,
                    imageName: "Check",
                    rows: rows,
                    description: signal.description,
                    applySignal: {
                        applySignalSheet = true
                    }
                )
                .padding(.top, normalizeHeight(16))
            }

            if !positionsVM.openSignalPositions.isEmpty {
                SignalPositionsList(
                    mode: "MARKET",
                    onTapPosition: { onOpenMarket() }
                )
                .padding(.horizontal, -normalizeWidth(16))
            } else {
                Text("There is no Signal Position")
                    .font(.dmSans(normalize(20), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(16))

                Text("There are no signal positions yet.")
                    .font(.dmSans(normalize(14), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
                    .padding(.top, normalizeHeight(16))
                    .padding(.bottom, normalizeHeight(16))
            }

            //MARK: Current Market and Charts

            VStack(spacing: 0) {
                Text(signalVM.signalData?.currentMarket ?? "Current Market")
                    .font(.inter(normalize(15), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(10))

                Text(signalVM.signalData?.marketTrend ?? "No Trend")
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(20))

                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(.colorTextDark.opacity(0.1))
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(12))

                TrendChart(trendValue: signalVM.signalData?.trendValue ?? 0)
            }
            .padding(.vertical, normalizeHeight(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(.colorBlack.opacity(0.2))
            )

            Probabilities()
                .padding(.top, normalizeHeight(16))
        }
    }

    private func refreshView() {
        DispatchQueue.main.async {
            userVM.getUserWallet(forceRefresh: true)
            signalVM.getCurrentSignal(forceRefresh: true)
            positionsVM.refreshPositions(
                targetStatus: "OPEN",
                mode: "MARKET",
                forceRefresh: true
            )
        }
    }

    private func setupView() {
        DispatchQueue.main.async {
            signalVM.getCurrentSignal()
            positionsVM.refreshPositions(
                targetStatus: "OPEN",
                mode: "MARKET",
                forceRefresh: true
            )
        }
    }

    private func handleApplySignal() {
        signalVM.applySignal {
            applySignalSheet = false
            DispatchQueue.main.async {
                userVM.getUserWallet(forceRefresh: true)
                positionsVM.refreshPositions(
                    targetStatus: "OPEN",
                    forceRefresh: true
                )
            }
        }
    }
}
