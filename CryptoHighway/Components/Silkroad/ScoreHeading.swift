//
//  ScoreHeading.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct ScoreHeading: View, Equatable {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var realTimeVM: RealTimeViewModel

    var leaderBoardButton = false
    var signalButton = false
    var walletButton = false

    static func == (lhs: ScoreHeading, rhs: ScoreHeading) -> Bool {
        return lhs.leaderBoardButton == rhs.leaderBoardButton
            && lhs.signalButton == rhs.signalButton
            && lhs.walletButton == rhs.walletButton
    }

    /// LFA-only launch'a uyumlu kompakt strip:
    ///   - Online count (leaderboard'a tap → .lfa modülü, plan §16 ile
    ///     post-launch trading/fun-games açılınca tekrar uygun module'a)
    ///   - GOLD balance (purchase'a tap)
    ///   - P1X balance (wallet'a tap)
    ///
    /// Plan §15.4 — USD balance launch'ta yok, P1X canonical currency.
    /// Plan §16 — uPNL (Pro tab) ve MTPI/Signal score post-launch
    /// dönüşümünde geri dönecek; o zaman bu view de §16.5'e göre remap
    /// edilmeli (terminology "MTPI" → "Daily Challenge index" vb.).
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Score(
                iconName: "ellipse",
                iconSize: 8,
                number: "\(formatToShortNumber(realTimeVM.onlineCount))",
                color: .colorPrimary1
            )
            .padding(.top, normalizeHeight(3))
            .padding(.leading, normalizeWidth(16))
            .onTapGesture {
                router.pushLeaderBoard(context: .lfa)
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
            .overlay { GoldChipIdentityHairline() }
            .onTapGesture {
                router.pushPurchase(tab: .gold)
            }
            .disabled(walletButton)

            Rectangle()
                .frame(width: normalizeWidth(1), height: normalizeHeight(30))

            WalletCoin(
                coinName: "P1X",
                coinValue: userVM.wallet.map {
                    formatToShortNumber($0.p1xBalance)
                } ?? "-",
                color: .colorTextDark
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

/// GOLD çipine kuşanılan doktrinin ince statik accent hairline'ı — her
/// ekranda görünen satın-alma girişine kimlik dokunuşu. brandGold DEĞİL:
/// satın-alınan Gold'a kazanılmış altın rengi verilmez, renk kaynağı
/// worn.accent (doktrin). Leaf @AppStorage: kimlik değişimi nadir + izole,
/// statik (repeatForever yok). worn=nil → hairline görünmez, çipin nötr
/// hali birebir korunur. .allowsHitTesting(false) tap rotasını korur.
private struct GoldChipIdentityHairline: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""

    private var accent: Color? { IdentitySet(rawValue: wornRaw)?.accent }

    var body: some View {
        if let accent {
            Rectangle()
                .strokeBorder(accent.opacity(0.30), lineWidth: normalizeWidth(1))
                .allowsHitTesting(false)
        }
    }
}

#Preview {
    ScoreHeading()
        .environmentObject(UserViewModel())
        .environmentObject(RealTimeViewModel())
        .environmentObject(SignalViewModel())
}
