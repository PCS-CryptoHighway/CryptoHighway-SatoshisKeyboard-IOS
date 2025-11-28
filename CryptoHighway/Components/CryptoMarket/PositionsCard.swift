//
//  PositionsCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI

struct PositionsCard: View {
    var coinName: String = "PEPEUSDT"
    var leverage: Int = 100
    var side: String = "Bull"
    var sideColor: Color = .colorPrimary1
    var sizeUsd: String = "2381.52"
    var marginUsd: String = "2381.52"
    var pnlUsd: String = "4761.16"
    var entryPrice: String = "114300.01"
    var currentPrice: String = "118000"
    var tpSl: () -> Void = {}
    var closePosition: () -> Void = {}
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: normalizeWidth(28)) {
                Text(prettySymbol(coinName))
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

                    Text("$\(formattedPrice(sizeUsd))")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }

                HStack {
                    Text("Net Value")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    Text("$\(formattedPrice(marginUsd))")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                }

                HStack {
                    HStack {
                        Text("PNL")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextDark)

                        Spacer()

                        if pnlUsd.hasPrefix("-") {
                            Text("$-\(formattedPrice(pnlUsd))")
                                .font(.dmSans(normalize(12), weight: .medium))
                                .foregroundStyle(.colorTextDark)
                        } else {
                            Text("$+\(formattedPrice(pnlUsd))")
                                .font(.dmSans(normalize(12), weight: .medium))
                                .foregroundStyle(.colorTextDark)
                        }

                    }

                    Spacer()

                    if pnlUsd.hasPrefix("-") {
                        Text(
                            "(\(String(format: "%.2f",(pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd))))%)"
                        )
                        .font(.dmSans(normalize(8), weight: .medium))
                        .foregroundStyle(.colorError)
                    } else {
                        Text(
                            "(+\(String(format: "%.2f",(pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd))))%)"
                        )
                        .font(.dmSans(normalize(8), weight: .medium))
                        .foregroundStyle(.colorPrimary1)
                    }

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
                    Text("Entry Price")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    Text("$\(formattedPrice(entryPrice))")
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
                    Text("Liq. Price")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    Text("$118.049,04")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }

                HStack {
                    Button {
                        //Edit Colleteral Button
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
                    .opacity(0) //MARK: This button is feature

                    Spacer()

                    Button {
                        //TP/SL Action
                        tpSl()
                    } label: {
                        Text("TP / SL")
                            .font(.dmSans(normalize(12), weight: .regular))
                            .foregroundStyle(.colorTextDark)
                    }

                    Spacer()

                    Button {
                        //Close Position Action
                        closePosition()
                    } label: {
                        Text("Close Position")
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
    PositionsCard()
}
