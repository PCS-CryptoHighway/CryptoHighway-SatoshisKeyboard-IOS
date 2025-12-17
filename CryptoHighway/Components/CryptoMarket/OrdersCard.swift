//
//  OrdersCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 29.10.2025.
//

import SwiftUI

struct OrdersCard: View {
    var coinName: String = "PEPEUSDT"
    var leverage: String = "100"
    var side: String = "Bull"
    var sideColor: Color = .colorPrimary1
    var sizeUsd: String = "10000"
    var marginUsd: String = "100"
    var limitPrice: String = "90000"
    var tpSl: () -> Void = {}
    var cancelOrder: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Text(side)
                    .textCase(.uppercase)
                    .font(.dmSans(normalize(14), weight: .semibold))
                    .foregroundStyle(sideColor)

                HStack {
                    Text("\(prettySymbol(coinName)) \(leverage)")
                        .font(.dmSans(normalize(14), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    Spacer()
                }
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.horizontal, normalizeWidth(10))
            .background(
                Rectangle()
                    .foregroundStyle(.colorSurfaceDark)
            )

            VStack(spacing: normalizeHeight(6)) {
                HStack {
                    Text("Size")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    Text("$\(sizeUsd)")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }

                HStack {
                    Text("Net Value")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.yellow)

                    Spacer()

                    Text("$\(marginUsd)")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.yellow)

                }
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.leading, normalizeWidth(10))
            .padding(.trailing, normalizeWidth(13))
            .background(
                ZStack(alignment: .bottom) {
                    Rectangle()
                        .foregroundStyle(.colorSurfaceDark3)

                    Rectangle()
                        .fill(Color.colorTextDark)
                        .frame(height: 0.5)
                }
            )

            VStack(spacing: normalizeHeight(6)) {
                HStack {
                    Text("Limit Price")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    Text("$\(limitPrice)")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }

                HStack {
                    Text("Current Price")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    LivePriceText(
                        symbol: coinName,
                        font: .dmSans(normalize(12), weight: .medium)
                    )
                }

                ZStack {
                    Button {
                        tpSl()
                    } label: {
                        Text("TP / SL")
                            .font(.dmSans(normalize(12), weight: .regular))
                            .foregroundStyle(.colorTextDark)
                    }

                    HStack {

                        Spacer()

                        Button {
                            cancelOrder()
                        } label: {
                            Text(" Cancel Order ")
                                .font(.dmSans(normalize(12), weight: .medium))
                                .foregroundStyle(.colorTextDark)
                                .padding(.vertical, normalizeHeight(2))
                                .padding(.horizontal, normalizeWidth(4))
                                .background(
                                    RoundedRectangle(cornerRadius: normalize(4))
                                        .foregroundStyle(.colorSurfaceDark)
                                )
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            cancelOrder()
                        }
                    }

                }
                .padding(.top, normalizeHeight(10))
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.leading, normalizeWidth(10))
            .padding(.trailing, normalizeWidth(13))
            .background(
                Rectangle()
                    .foregroundStyle(.colorSurfaceDark3)
            )

        }
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    OrdersCard()
}

/*
 
*/
