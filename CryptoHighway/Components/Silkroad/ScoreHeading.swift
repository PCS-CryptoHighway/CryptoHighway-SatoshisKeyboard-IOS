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
    @State private var onlineCount: Int = 0
    var leaderBoardButton = false

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Score(iconName: "signals", iconSize: 13, number: "-097")
                .padding(.top, normalizeHeight(3))
                .padding(.leading, normalizeWidth(16))

            Score(iconName: "ellipse", iconSize: 8, number: "\(onlineCount)")
                .padding(.top, normalizeHeight(3))
                .padding(.leading, normalizeWidth(8))
                .onTapGesture {
                    router.pushLeaderBoard(from: currentMode)
                }
                .disabled(leaderBoardButton)

            Spacer()

            WalletCoin(
                coinName: "USD",
                coinValue: userVM.wallet.map {
                    formatToShortNumber($0.usdBalanceValue)
                } ?? "-"
            )
            WalletCoin(
                coinName: "PCS",
                coinValue: userVM.wallet.map {
                    formatToShortNumber($0.pcsBalanceValue)
                } ?? "-"
            )
            WalletCoin(coinName: "USDT", coinValue: "999K")
            WalletCoin(coinName: "P1X", coinValue: "999K")
        }
        .onAppear {
            userVM.getUserWallet()
            RealTimeCenter.shared.connect()
            RealTimeCenter.shared.subscribePresence()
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

    func formatToShortNumber(_ num: Double) -> String {
        switch num {
        case 1_000_000_000...:
            return "\(Int(floor(num / 1_000_000_000)))B"
        case 1_000_000...:
            return "\(Int(floor(num / 1_000_000)))M"
        case 1_000...:
            return "\(Int(floor(num / 1_000)))K"
        default:
            return "\(Int(num))"
        }
    }
}

#Preview {
    ScoreHeading()
}
