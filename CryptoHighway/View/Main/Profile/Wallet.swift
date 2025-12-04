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
        ZStack {
            Color.colorBackgroundDark
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Header(pageName: "Wallet") {
                    router.pop()
                }

                ScoreHeading(walletButton: true)

                HStack {
                    Text("Est. Total Value")
                        .font(.dmSans(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextMutedDark)

                    Image("Eye")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(14),
                            height: normalizeWidth(14)
                        )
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

                    Image("CaretDownFill")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(14),
                            height: normalizeWidth(14)
                        )
                        .foregroundStyle(.colorTextDark)

                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeWidth(10))

                HStack {
                    Text("Today PNL")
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

                ScrollView(showsIndicators: false) {

                    CryptoCard(
                        coinSymbol: "USD",
                        coinName: "Tether",
                        coinPrice: "0.00588865",
                        tetherPrice: "0.00042334 USDT",
                        PNL: "$1,55 (-3,08)",
                        averagePrice: "$445,59",
                    )

                }
                .padding(.top, normalizeHeight(8))

                Spacer()
            }
        }
    }
}

#Preview {
    Wallet()
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
}
