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
    @EnvironmentObject var clickVM: ClickViewModel
    var pageName: String = "Signal"
    let onOpenMarket: () -> Void

    init(pageName: String = "Signal", onOpenMarket: @escaping () -> Void = {}) {
        self.pageName = pageName
        self.onOpenMarket = onOpenMarket
    }

    @State private var applySignalSheet: Bool = false
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.colorBackgroundDark
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Header(pageName: pageName) {
                    router.pushProfile(from: .crypto)
                }

                ScoreHeading(signalButton: true)

                ScrollView(showsIndicators: false) {
                    SignalPositionCard(
                        positionName: signalVM.signalData?.truePositionLabel
                            ?? "",
                        imageName: "Check",
                        firstSpotPercentage:
                            "%\(signalVM.signalData?.assets[0].percentage ?? 00)",
                        firstSpotText:
                            "\(signalVM.signalData?.assets[0].symbol ?? "BTC")",
                        secondSpotPercentage:
                            "%\(signalVM.signalData?.assets[1].percentage ?? 00)",
                        secondSpotText:
                            "\(signalVM.signalData?.assets[1].symbol ?? "ETH")",
                        cashPercentage:
                            "%\(signalVM.signalData?.assets[2].percentage ?? 00)",
                        cashText:
                            "$ CASH",
                        applySignal: {
                            applySignalSheet = true
                        }
                    )
                    .padding(.top, normalizeHeight(16))

                    //MARK: Current Market and Charts

                    VStack(spacing: 0) {
                        HStack(spacing: normalizeWidth(16)) {
                            Text("Current Market")
                                .font(.dmSans(normalize(16), weight: .bold))
                                .foregroundStyle(.colorTextDark)

                            HStack(spacing: normalizeWidth(4)) {
                                Text(signalVM.signalData?.currentMarket ?? "")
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
                    .padding(.top, normalizeHeight(56))
                    .padding(.horizontal, normalizeWidth(16))

                    if !positionsVM.openPositions.isEmpty {
                        PositionsList(
                            mode: "MARKET",
                            isButtonVisible: false,
                            onTapPosition: { onOpenMarket() }
                        )
                    }
                }

                Spacer()
            }
            FireButton(action: {
                clickVM.click {
                    userVM.getUserWallet(forceRefresh: true)
                }
            })
                .padding()
        }
        .onAppear {
            DispatchQueue.main.async {
                signalVM.getCurrentSignal()
                positionsVM.refreshPositions(
                    targetStatus: "OPEN",
                    mode: "MARKET"
                )
            }
        }
        .sheet(isPresented: $applySignalSheet) {
            applySignalSheet = false
        } content: {
            DeleteItemSheet(
                title: "Apply Signal",
                description:
                    "This action will affect open positions. Do you want to continue?",
                actionButtonName: "Apply"
            ) {
                //Apply Signal
            }
            .presentationDragIndicator(.visible)
        }
    }
}

#Preview {
    Signal()
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(PositionsViewModel())
        .environmentObject(ClickViewModel())
}
