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
    @EnvironmentObject var userVM: UserViewModel
    @State private var selectedTab: Int = 0

    /// Subscription'ın sadece bir kez yapılmasını sağlayan flag
    @State private var didConnectSocket = false
    @State private var isVisible = true

    var body: some View {

        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            ActivityBackgroundImage()

            if isVisible {
                VStack(spacing: 0) {
                    ///Activity Header
                    ActivityHeader(
                        selectedTab: $selectedTab, avatarUrl: authVM.user?.avatarUrl ?? "Unknown"
                    )

                    Text(authVM.user?.username ?? "")
                        .font(.inter(normalize(14), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.8))
                        .padding(.top, normalizeHeight(21))

                    Text("$\(formattedPrice(userVM.wallet?.usdBalance ?? ""))")
                        .foregroundStyle(.colorTextDark)
                        .font(.inter(normalize(40), weight: .semibold))
                        .padding(.top, normalizeHeight(8))

                    HStack {
                        ActivityItemButton(
                            icon: "chips-circle",
                            text: "Chips Circle"
                        ) {
                            router.pushWallet()
                        }

                        ActivityItemButton(
                            icon: "bodies-circle",
                            text: "Bodies Circle"
                        ) {
                            print("Buy tapped")
                        }

                        ActivityItemButton(
                            icon: "bodies-circle",
                            text: "Bodies Circle"
                        ) {
                            print("Items tapped")
                        }

                    }
                    .padding(.top, normalizeHeight(24))

                    ActivityPnl(unrealizedPnl: userVM.unrealizedPnl, projectedUsd: userVM.projectedUsd)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(36))

                    ///Instant Combo
                    HStack {
                        VStack(alignment: .leading, spacing: normalizeHeight(8))
                        {
                            Text("Instant Combo")
                                .foregroundStyle(.colorTextDark)
                                .font(.inter(normalize(16), weight: .bold))

                            Text(
                                "Rum tender fluke killick\nblack yard spirits blow"
                            )
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                            .font(.inter(normalize(12), weight: .medium))
                            .multilineTextAlignment(.leading)
                        }

                        Spacer()

                    }
                    .padding(.vertical, normalizeHeight(24))
                    .padding(.horizontal, normalizeHeight(16))
                    .overlay(alignment: .trailing) {
                        LFAButton()
                            .padding(.top, normalizeHeight(80))
                            .padding(.trailing, normalizeHeight(20))
                    }
                    .background(
                        RoundedRectangle(cornerRadius: normalize(14))
                            .foregroundStyle(Color(hex: "00917D"))
                            .frame(maxHeight: normalizeHeight(104))
                    )
                    .padding(.horizontal, normalizeHeight(16))
                    .padding(.top, normalizeHeight(12))

                    Spacer()
                }
            }
            else {
                Color.clear
            }

        }
        .onAppear {
            isVisible = true
            userVM.getUserItems()
            userVM.getUserWallet()
        }
        .listenToLiveEquity(using: userVM)
        .onDisappear{
            isVisible = false
        }
    }
}

#Preview {
    ActivityView()
        .environmentObject(AuthViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(LFAViewModel())
        .environmentObject(LFAStore())
}
