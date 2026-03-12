//
//  ScoreHeading.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct ScoreHeading: View, Equatable {
    @EnvironmentObject private var router: MainFlowRouter
    @Environment(\.pageContext) private var activeContext
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var realTimeVM: RealTimeViewModel
    @EnvironmentObject private var signalVM: SignalViewModel
    
    var leaderBoardButton = false
    var signalButton = false
    var walletButton = false

    static func == (lhs: ScoreHeading, rhs: ScoreHeading) -> Bool {
        return lhs.leaderBoardButton == rhs.leaderBoardButton
            && lhs.signalButton == rhs.signalButton
            && lhs.walletButton == rhs.walletButton
    }

    private var pnlColor: Color {
        if realTimeVM.unrealizedPnl < 0 {
            return .colorError
        } else if realTimeVM.unrealizedPnl > 0 {
            return .colorPrimary1
        } else {
            return .colorTextMutedDark2
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            let mtpi = signalVM.signalData?.mtpiValue ?? 0
            let textColor =
                mtpi > 0 ? Color.colorPrimary1 : Color.colorError
            Score(
                iconName: "signals",
                iconSize: 13,
                number: "\(mtpi)",
                color: textColor,
                textColor: textColor
            )
            .padding(.top, normalizeHeight(3))
            .padding(.leading, normalizeWidth(16))
            .onTapGesture {
                router.pushSignal()
            }
            .disabled(signalButton)

            Score(
                iconName: "ellipse",
                iconSize: 8,
                number: "\(formatToShortNumber(realTimeVM.onlineCount))",
                color: .colorPrimary1
            )
            .padding(.top, normalizeHeight(3))
            .padding(.leading, normalizeWidth(8))
            .onTapGesture {
                router.pushLeaderBoard(context: activeContext)
            }
            .disabled(leaderBoardButton)

            Spacer()

            WalletCoin(
                coinName: "GOLD",
                coinValue: userVM.goldItem.map {
                    formatToShortNumber($0.availableQuantity)
                } ?? "-",
                color: .colorPrimary2
            )

            Rectangle()
                .frame(width: normalizeWidth(1), height: normalizeHeight(30))

            WalletCoin(
                coinName: "uPNL",
                coinValue: realTimeVM.projectedUsd == "0"
                    ? "?" : formatToShortNumber(realTimeVM.projectedUsd),
                color: pnlColor
            )
            .monospacedDigit()
            .contentTransition(
                .numericText(countsDown: realTimeVM.unrealizedPnl < 0)
            )
            .animation(.default, value: realTimeVM.projectedUsd)
            .onTapGesture {
                router.pushWallet()
            }
            .disabled(walletButton)

            Rectangle()
                .frame(width: normalizeWidth(1), height: normalizeHeight(30))

            WalletCoin(
                coinName: "USD",
                coinValue: userVM.wallet.map {
                    formatToShortNumber($0.usdBalance)
                } ?? "-"
            )
            .onTapGesture {
                router.pushWallet()
            }
            .disabled(walletButton)
        }
        .onAppear {
            DispatchQueue.main.async {
                userVM.getUserWallet()
                userVM.getUserItems()
            }
        }
    }
}

#Preview {
    ScoreHeading()
        .environmentObject(UserViewModel())
        .environmentObject(RealTimeViewModel())
        .environmentObject(SignalViewModel())
}
