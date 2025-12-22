//
//  ScoreHeading.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import Combine
import SwiftUI

struct ScoreHeading: View {
    @EnvironmentObject private var router: MainFlowRouter
    @Environment(\.suiteMode) private var currentMode: MainTabView.SuiteMode
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var signalVM: SignalViewModel
    @State private var onlineCount: Int = 0
    var leaderBoardButton = false
    var signalButton = false
    var walletButton = false
    
    private var pnlColor: Color {
        if userVM.unrealizedPnl < 0 {
            return .colorError
        }else if userVM.unrealizedPnl > 0 {
            return .colorPrimary1
        }else{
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
                number: "\(formatToShortNumber(onlineCount))",
                color: .colorPrimary1
            )
            .padding(.top, normalizeHeight(3))
            .padding(.leading, normalizeWidth(8))
            .onTapGesture {
                router.pushLeaderBoard(from: currentMode)
            }
            .disabled(leaderBoardButton)

            Spacer()

            WalletCoin(
                coinName: "GOLD",
                coinValue: userVM.wallet.map {
                    formatToShortNumber($0.goldBalanceValue)
                } ?? "-",
                color: .colorPrimary2
            )

            Rectangle()
                .frame(width: normalizeWidth(1), height: normalizeHeight(30))

            WalletCoin(
                coinName: "uPNL",
                coinValue: userVM.projectedUsd == "0" ? "?" :  formatToShortNumber(userVM.projectedUsd),
                color: pnlColor
            )
            .onTapGesture {
                router.pushWallet()
            }
            .disabled(walletButton)

            Rectangle()
                .frame(width: normalizeWidth(1), height: normalizeHeight(30))

            WalletCoin(
                coinName: "USD",
                coinValue: userVM.wallet.map {
                    formatToShortNumber($0.usdBalanceValue)
                } ?? "-"
            )
            .onTapGesture {
                router.pushWallet()
            }
            .disabled(walletButton)

            //            Rectangle()
            //                .frame(width: normalizeWidth(1), height: normalizeHeight(30))
            //                .foregroundStyle(.colorTextMutedDark2)
            //
            //            WalletCoin(
            //                coinName: "PCS",
            //                coinValue: userVM.wallet.map {
            //                    formatToShortNumber($0.pcsBalanceValue)
            //                } ?? "-"
            //            )
            //MARK: CryptoHighway Akışı Eklendiğinde açılacak.
            //            Rectangle()
            //                .frame(width: normalizeWidth(1), height: normalizeHeight(30))
            //                .foregroundStyle(.colorTextMutedDark2)
            //            WalletCoin(coinName: "USDT", coinValue: formatToShortNumber("999999"))
            //            Rectangle()
            //                .frame(width: normalizeWidth(1), height: normalizeHeight(30))
            //                .foregroundStyle(.colorTextMutedDark2)
            //            WalletCoin(coinName: "P1X", coinValue: formatToShortNumber("999000"))
        }
        .onAppear {
            DispatchQueue.main.async {
                userVM.getUserWallet()
                RealTimeCenter.shared.connect()
                RealTimeCenter.shared.subscribePresence()
                RealTimeCenter.shared.subscribeEquity()
            }
        }
        .onReceive(
            RealTimeCenter.shared.service.onlineCount
                .receive(on: DispatchQueue.main)
        ) { count in
            onlineCount = count
        }
        .onReceive(
            RealTimeCenter.shared.service.statePublisher
                .receive(on: DispatchQueue.main)
        ) { state in
            if case .connected = state {
                RealTimeCenter.shared.subscribePresence()
                RealTimeCenter.shared.subscribeEquity()
            }
        }
    }
}

#Preview {
    ScoreHeading()
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
}
