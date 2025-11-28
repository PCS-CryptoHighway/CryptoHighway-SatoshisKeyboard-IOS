//
//  TradesCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.11.2025.
//

import SwiftUI

struct TradesCard: View {
    var coinName: String = "PEPEUSDT"
    var leverage: Int = 100
    var side: String = "Bull"
    var sideColor: Color = Color.colorPrimary1
    var sizeUsd: String = "2381.52"
    var marginUsd: String = "2381.52"
    var pnlUsd: String = "4761.16"
    var entryPrice: String = "114300.01"
    var closePrice: String = "118000"
    var liqPrice: String = "118312.34"
    var closeReason: String = "MANUAL"
    var closedAt: String = "2025-11-04T10:18:09.509Z"
    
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

                HStack {
                    Text("\(formattedLocalDate(closedAt))")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }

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
                    Text("Close Price")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    Text("$\(formattedPrice(closePrice))")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                }

                HStack {
                    Text("Close Reason")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    Text(closeReason)
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                }

                HStack {
                    Text("Liq. Price")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    Text("\(formattedPrice(liqPrice))")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }

                HStack {
                    HStack {
                        Text("Realize PNL")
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
                RoundedRectangle(cornerRadius: normalize(2))
                    .foregroundStyle(.colorSurfaceDark3)
            )

        }
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    TradesCard()
}
