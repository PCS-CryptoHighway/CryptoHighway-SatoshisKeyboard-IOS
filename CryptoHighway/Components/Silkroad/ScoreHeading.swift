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

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Score(
                iconName: "signals",
                iconSize: 13,
                number: "\(signalVM.signalData?.mtpiValue ?? 0)"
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
                number: "\(formatToShortNumber(onlineCount))"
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
                } ?? "-"
            )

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
            }
        }
    }
}

#Preview {
    ScoreHeading()
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
}
