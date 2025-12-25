//
//  Wallet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct Wallet: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @State private var selection: Int = 0
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                ScrollView (showsIndicators: false) {
                    VStack(spacing: 0) {
                        Header(pageName: "Wallet") {
                            router.pop()
                        }
                        
                        ScoreHeading(walletButton: true)
                        
                        HStack {
                            Text("Est. Total Value")
                                .font(.dmSans(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextMutedDark)
                            
                            Spacer()
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeWidth(16))
                        
                        HStack {
                            Text("0,004")
                                .font(.dmSans(normalize(32), weight: .semibold))
                                .foregroundStyle(.colorTextDark)
                            
                            Text("BTC")
                                .font(.dmSans(normalize(13), weight: .medium))
                                .foregroundStyle(.colorTextDark)
                                .padding(.leading, normalizeWidth(12))
                            
                            Spacer()
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeWidth(10))
                        
                        HStack {
                            Text("Today PNL")
                                .font(.dmSans(normalize(12), weight: .medium))
                                .foregroundStyle(.colorTextDark)
                                .padding(.top, normalizeWidth(8))
                            
                            Text("\(userVM.wallet?.pnl.total.amount ?? "-")%")
                                .font(.dmSans(normalize(12), weight: .medium))
                                .foregroundStyle(.colorTextDark)
                                .padding(.top, normalizeWidth(8))
                            
                            Spacer()
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        
                        HStack {
                            UnderlineSegmentedPickerWithoutFrame(
                                selection: $selection,
                                items: ["Play Money"],
                                color: .colorPrimary2
                            )
                            
                            Spacer()
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeWidth(36))
                        
                        VStack {
                            
                            CryptoCard(
                                coinSymbol: "USD",
                                coinName: "USD",
                                coinPrice: "\(userVM.wallet?.usdBalance ?? "-")",
                                tetherPrice: "\(userVM.wallet?.usdBalance ?? "-") USD",
                                PNL: "\(userVM.wallet?.pnl.usd.amount ?? "-")"
                            )
                            
                            CryptoCard(
                                coinSymbol: "GOLD",
                                coinName: "GOLD",
                                coinPrice: "\(userVM.wallet?.goldBalance ?? "-")",
                                tetherPrice: "\(userVM.wallet?.goldBalance ?? "-") GOLD",
                                PNL: "\(userVM.wallet?.pnl.gold.amount ?? "-")"
                            )
                            
                        }
                        .padding(.top, normalizeHeight(8))
                        
                        Spacer()
                    }
                }
            }
            .refreshable {
                userVM.getUserWallet(forceRefresh: true)
            }
        }
    }
}

#Preview {
    Wallet()
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(AuthViewModel())
}
