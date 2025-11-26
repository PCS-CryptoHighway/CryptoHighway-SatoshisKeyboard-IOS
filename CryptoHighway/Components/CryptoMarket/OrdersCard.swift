//
//  OrdersCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 29.10.2025.
//

import SwiftUI

struct OrdersCard: View {
    var coinName: String = "PEPE / USDT"
    var leverage: Int = 100
    var side: String = "Bull"
    var sideColor: Color = .colorPrimary1
    var sizeUsd: String = "10000"
    var marginUsd: String = "100"
    var limitPrice: String = "90000"
    var currentPrice: String = "118000"
    var editColleteral: () -> Void = {}
    var tpSl: () -> Void = {}
    var cancelOrder: () -> Void = {}
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: normalizeWidth(28)) {
                Text("\(coinName)")
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Text("\(leverage)x")
                    .font(.dmSans(normalize(14), weight: .regular))
                    .foregroundStyle(.colorTextDark)

                Text(side)
                    .font(.dmSans(normalize(14), weight: .semibold))
                    .foregroundStyle(sideColor)

                Spacer()
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.horizontal, normalizeWidth(10))
            .background(
                RoundedRectangle(cornerRadius: normalize(2))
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
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    Text("$\(marginUsd)")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                }
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.leading, normalizeWidth(10))
            .padding(.trailing, normalizeWidth(30))
            .background(
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: normalize(2))
                        .foregroundStyle(.colorSurfaceDark3)

                    Rectangle()
                        .fill(Color.colorTextDark)
                        .frame(height: 0.5)
                        .padding(.horizontal, 2)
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

                    Text("$\(currentPrice)")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                }

                HStack {
                    Button {
                        editColleteral()
                    } label: {
                        Text("Edit Collateral")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextDark)
                            .padding(.vertical, normalizeHeight(2))
                            .padding(.horizontal, normalizeWidth(4))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(4))
                                    .foregroundStyle(.colorSurfaceDark)
                            )
                    }
                    .opacity(0) //MARK: This button is feature.

                    Spacer()

                    Button {
                        tpSl()
                    } label: {
                        Text("TP / SL")
                            .font(.dmSans(normalize(12), weight: .regular))
                            .foregroundStyle(.colorTextDark)
                    }

                    Spacer()

                    Button {
                        cancelOrder()
                    } label: {
                        Text("Cancel Order")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextDark)
                            .padding(.vertical, normalizeHeight(2))
                            .padding(.horizontal, normalizeWidth(4))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(4))
                                    .foregroundStyle(.colorSurfaceDark)
                            )
                            .padding(.trailing, -normalizeWidth(20))
                    }

                  

                }
                .padding(.top, normalizeHeight(10))
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.leading, normalizeWidth(10))
            .padding(.trailing, normalizeWidth(30))
            .background(
                RoundedRectangle(cornerRadius: normalize(2))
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
