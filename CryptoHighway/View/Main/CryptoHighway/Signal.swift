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
    var pageName: String = "Signal"
    @State private var applySignalSheet: Bool = false
    var body: some View {
        ZStack {
            Color.colorBackgroundDark
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Header(pageName: pageName) {
                    router.pushProfile(from: .crypto)
                }

                ScoreHeading()

                SignalPositionCard(
                    positionName: signalVM.signalData?.truePositionLabel ?? "",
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
                        "\(signalVM.signalData?.assets[2].symbol ?? "USDT")",
                    applySignal: {
                        applySignalSheet = true
                    }
                )
                .padding(.top, normalizeHeight(16))

                //MARK: Current Market and Charts
                ScrollView(showsIndicators: false) {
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

                        ZStack(alignment: .center) {
                            Image("signalArrow")
                            let amount = signalVM.signalData?.trendValue ?? 0
                            CenterZeroBar(
                                width: normalizeWidth(180),
                                height: normalizeHeight(20),
                                amount: abs(amount),
                                direction: amount >= 0 ? .right : .left
                            )
                            .padding(.bottom, normalizeHeight(20))
                            Image("arrowValues")
                        }
                        .padding(.top, normalizeHeight(24))

                        HStack {
                            Text("Medium Term Probability: ")
                                .font(.dmSans(normalize(14), weight: .bold))
                                .foregroundStyle(.colorTextDark)

                            Text(
                                signalVM.signalData?.mediumTermProbability ?? ""
                            )
                            .font(.dmSans(normalize(14), weight: .regular))
                            .foregroundStyle(.colorTextMutedDark)
                        }
                        .padding(.top, normalizeHeight(35))

                        ZStack {
                            // Visual ring
                            let mtpi = signalVM.signalData?.mtpiValue ?? 0
                            RingChart(
                                rightProgress: map01ToRing(mtpi),
                                leftProgress: 0.0
                            )
                            Text("MTPI")
                                .font(.dmSans(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextDark)
                        }
                        .padding(.top, normalizeHeight(24))

                        HStack {
                            Text("Long Term Probability: ")
                                .font(.dmSans(normalize(14), weight: .bold))
                                .foregroundStyle(.colorTextDark)

                            Text(signalVM.signalData?.longTermProbability ?? "")
                                .font(.dmSans(normalize(14), weight: .regular))
                                .foregroundStyle(.colorTextMutedDark)
                        }
                        .padding(.top, normalizeHeight(35))

                        ZStack(alignment: .center) {
                            // Visual ring
                            let ltpi = signalVM.signalData?.ltpiValue ?? 0
                            RingChart(
                                rightProgress: 0.0,
                                leftProgress: map01ToRing(ltpi)
                            )
                            Text("LTPI")
                                .font(.dmSans(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextDark)
                        }
                        .padding(.top, normalizeHeight(24))
                        .padding(.bottom, normalizeHeight(15))
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .background(
                        RoundedRectangle(cornerRadius: normalize(4))
                            .foregroundStyle(.colorSurfaceDark)
                    )
                    .padding(.top, normalizeHeight(56))
                    .padding(.horizontal, normalizeWidth(16))
                }

                Spacer()
            }
        }
        .onAppear {
            DispatchQueue.main.async {
                signalVM.getCurrentSignal()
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

    // 0...1  -->  0...0.4
    @inline(__always)
    func map01ToRing(_ v: Double, cap: Double = 0.4) -> CGFloat {
        let clamped = Swift.max(0.0, Swift.min(1.0, v))
        return CGFloat(clamped * cap)
    }
}

#Preview {
    Signal()
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
}
