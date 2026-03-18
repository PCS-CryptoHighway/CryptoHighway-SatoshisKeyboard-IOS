//
//  ActivityView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.01.2026.
//

import SwiftUI

struct ActivityView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
//    @EnvironmentObject var positionsVM: PositionsViewModel
//    @EnvironmentObject var userVM: UserViewModel
//    @EnvironmentObject var pnlStatsVM: PnlStatsViewModel

    @State private var selectedHeaderTab: Int = 0

    var body: some View {

        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
//
//            ActivityBackgroundImage()
//
//            VStack(spacing: 0) {
//                ///Activity Header
                HeaderView(
                    selectedTab: $selectedHeaderTab,
                    avatarUrl: authVM.user?.avatarUrl ?? "Unknown"
                )
//
//                ScrollView(showsIndicators: false) {
//                    Text(authVM.user?.username ?? "")
//                        .font(.inter(normalize(14), weight: .semibold))
//                        .foregroundStyle(.colorTextDark.opacity(0.8))
//                        .padding(.top, normalizeHeight(21))
//
//                    Text(
//                        "$\(formatToShortNumber(userVM.wallet?.usdBalance ?? ""))"
//                    )
//                    .foregroundStyle(.colorTextDark)
//                    .font(.inter(normalize(40), weight: .semibold))
//                    .padding(.top, normalizeHeight(8))
//
//                    ActivityItemsView(itemAction: {
//                        router.pushInventory()
//                    })
//                    .padding(.top, normalizeHeight(24))
//
//                    ActivityPnl(
//                        pnl24h: pnlStatsVM.pnlStats?.data.pnl24h.percentage ?? 0,
//                        pnl7d: pnlStatsVM.pnlStats?.data.pnl7d.percentage ?? 0,
//                        isLoading: pnlStatsVM.isLoading
//                    )
//                    .padding(.horizontal, normalizeWidth(16))
//                    .padding(.top, normalizeHeight(36))
//
//                    InstantComboView()
//                        .padding(.horizontal, normalizeHeight(16))
//                        .padding(.top, normalizeHeight(12))
//
//                    CustomTextButton(text: "Open LFA")
//                        .padding(.top, normalizeHeight(12))
//
//                    ActivityCard(
//                        title: "Implement Signals",
//                        description:
//                            "Rum tender fluke killick\nblack yard spirits blow.",
//                        openString: "Open Signals",
//                        openValue: "\(positionsVM.openSignalPositions.count)",
//                        imageName: "2gold"
//                    )
//                    .padding(.horizontal, normalizeWidth(16))
//                    .padding(.top, normalizeHeight(20))
//                    .onTapGesture {
//                        hapticFeedback()
//                        router.pushSignal()
//                    }
//
//                    Rectangle()
//                        .frame(height: 1)
//                        .foregroundStyle(.colorTextDark.opacity(0.05))
//                        .padding(.top, normalizeHeight(12))
//                        .padding(.horizontal, normalizeWidth(16))
//
//                    ActivityCard(
//                        title: "Crypto Market",
//                        description:
//                            "Hang main seven ipsum\nblimey lubber clipper aft no.",
//                        openString: "Open Positions",
//                        openValue: "\(positionsVM.openPositions.count)",
//                        imageName: "crypto_market",
//                        bgColor: Color(hex: "330909")
//                    )
//                    .padding(.horizontal, normalizeWidth(16))
//                    .padding(.top, normalizeHeight(12))
//
//                    CustomTextButton(
//                        text: "Open Market",
//                        action: {
//                            router.navigateToTerminal(.crypto)
//                        }
//                    )
//                    .padding(.top, normalizeHeight(20))
//                    .padding(.bottom, normalizeHeight(28))
//                }
//            }
        }
//        .onAppear {
//            DispatchQueue.main.async {
//                userVM.getUserItems()
//                userVM.getUserWallet()
//        print("Activity View On Appear Refresh Position")
//                positionsVM.refreshPositions(forceRefresh: true)
//                pnlStatsVM.getPnlStats()
//            }
//        }
//        .refreshable {
//            DispatchQueue.main.async {
//                userVM.getUserItems()
//                userVM.getUserWallet()
        //        print("Activity View On Disappear Refresh Position")
//                positionsVM.refreshPositions(forceRefresh: true)
//                pnlStatsVM.getPnlStats()
//            }
//        }
    }
}

#Preview {
    ActivityView()
        .environmentObject(AuthViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(LFAViewModel())
        .environmentObject(LFAStore())
        .environmentObject(PositionsViewModel())
        .environmentObject(PnlStatsViewModel())
        .environmentObject(MainFlowRouter())
}
