//
//  OrdersCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 29.10.2025.
//

import SwiftUI

struct OrdersCard: View {
    var coinName: String = "PEPEUSDT"
    var leverage: Int = 100
    var side: String = "Long" // Plan §60 — Apple-safe terminology
    var sideColor: Color = .colorPrimary1
    var sizeUsd: String = "10000"
    var marginUsd: String = "100"
    var limitPrice: String = "90000"
    var tpSl: () -> Void = {}
    var cancelOrder: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {

            HStack {
                CoinIconView(symbol: coinName, size: normalizeWidth(20))

                Text("\(prettySymbol(coinName))")
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(.colorTextDark)

                Text("\(leverage)x \(side)")
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorPrimary1)
                    .padding(.vertical, normalizeHeight(3.5))
                    .padding(.horizontal, normalizeWidth(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(.colorPrimary1.opacity(0.1))
                    )

                // Apple 3.1.5(a) — simüle order işareti.
                Text("SIM")
                    .font(.inter(normalize(9), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .padding(.vertical, normalizeHeight(3))
                    .padding(.horizontal, normalizeWidth(6))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(.colorTextDark.opacity(0.08))
                    )

                Spacer()

                Button {
                    hapticFeedback()
                } label: {
                    Image("export")
                        .resizable()
                        .frame(
                            width: normalizeWidth(16),
                            height: normalizeWidth(16)
                        )
                }

            }

            HStack {
                VStack(alignment: .leading) {
                    Text("Value")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))

                    Text("$\(formattedPrice(marginUsd))")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                        .contentTransition(.numericText())

                    Text("Limit Price")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(12))

                    Text("$\(formattedPrice(limitPrice))")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                        .contentTransition(.numericText())

                    Text("Size")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(12))

                    Text("$\(formattedPrice(sizeUsd))")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .contentTransition(.numericText())

                }
                .padding(.top, normalizeHeight(16))

                Spacer()

            }

            HStack {
                Spacer()
                
                Button {
                    hapticFeedback()
                    tpSl()
                } label: {
                    Text("Add TPSL")
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                        .padding(.vertical, normalizeHeight(6))
                        .padding(.horizontal, normalizeWidth(8))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(.colorTextDark.opacity(0.1))
                        )
                }
                .buttonStyle(LFAPressStyle())

                Button {
                    hapticFeedback()
                    cancelOrder()
                } label: {
                    Text("Close")
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(.brand)
                        .padding(.vertical, normalizeHeight(6))
                        .padding(.horizontal, normalizeWidth(8))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(.brand.opacity(0.1))
                        )
                }
                .buttonStyle(LFAPressStyle())
            }
            .padding(.top, normalizeHeight(16))
        }
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .foregroundStyle(Color(hex: "020E14"))
        )
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    OrdersCard()
}

/*
 
*/
