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
            ZStack(alignment: .bottom) {
                Color.colorTabBar
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Header(pageName: pageName) {
                        router.pushProfile(context: .signal)
                    }

                    ScoreHeading(signalButton: true)

                    scrollContent(geo: geo)

                    Spacer()
                }

            }
            .ignoresSafeArea(edges: .bottom)
            .listenToLiveEquity(using: userVM)
            .refreshable {
                refreshView()
            }
            .onAppear(perform: setupView)
            .sheet(isPresented: $applySignalSheet) {
                applySignalSheet = false
            } content: {
                DeleteItemSheet(
                    title: "Apply Signal",
                    description:
                        "This action will affect open positions. Do you want to continue?",
                    actionButtonName: "Apply",
                    action: handleApplySignal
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
                HStack(spacing: normalizeWidth(16)) {
                    Text("Current Market")
                        .font(.dmSans(normalize(16), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    HStack(spacing: normalizeWidth(4)) {
                        Text(
                            signalVM.signalData?.currentMarket ?? ""
                        )
                        .font(
                            .dmSans(normalize(14), weight: .regular)
                        )
                        .foregroundStyle(.colorError)

                        Image("XThin")
                            .resizable()
                            .renderingMode(.template)
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                            .foregroundStyle(.colorError)
                    }

                    Image("Info")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(24),
                            height: normalizeWidth(24)
                        )
                        .foregroundStyle(.colorSurfaceDark4)
                        .padding(.leading, normalizeWidth(11))
                }
                .padding(.trailing, normalizeWidth(10))
                .padding(.leading, normalizeWidth(40))
                .padding(.vertical, normalizeHeight(10))

                Text(signalVM.signalData?.marketTrend ?? "")
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(20))

                TrendChart()

                Probabilities()
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .background(
                RoundedRectangle(cornerRadius: normalize(4))
                    .foregroundStyle(.colorSurfaceDark)
            )
            .padding(.top, normalizeHeight(16))
            .padding(.horizontal, normalizeWidth(16))
        }
        .padding(.bottom, normalizeHeight(72))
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
