//
//  TradesCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.11.2025.
//

import SwiftUI

struct TradesCard: View {
    var coinName: String = "PEPEUSDT"
    var leverage: String = "100"
    var side: String = "BULL"
    var sideColor: Color = Color.colorPrimary1
    var sizeUsd: String = "2381.52"
    var marginUsd: String = "2381.52"
    var pnlUsd: String = "999.16"
    var entryPrice: String = "114300.01"
    var closePrice: String = "118000"
    var closeReason: String = "MANUAL"
    var closedAt: String = "2025-11-04T10:18:09.509Z"
    var isActioned: Bool = false

    private var isLoss: Bool {
        pnlUsd.hasPrefix("-")
    }

    private var pnlValueText: String {
        let sign = isLoss ? "-" : ""
        return "\(sign)$\(formatToShortNumber(pnlUsd))"
    }

    private var pnlPercentText: String {
        let percent = pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd)
        let formattedPercent = formatToShortNumber(percent)
        let sign = isLoss ? "-" : "+"
        return "\(sign)\(formattedPercent)%"
    }

    private var pnlPercentColor: Color {
        isLoss ? .colorError : .colorPrimary1
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Text(side)
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(sideColor)

                HStack {
                    Text("\(prettySymbol(coinName)) \(leverage)")
                        .font(.dmSans(normalize(14), weight: .bold))
                        .foregroundStyle(pnlPercentColor)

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
                ZStack {

                    HStack {
                        Text(pnlPercentText)
                            .font(.dmSans(normalize(14), weight: .bold))
                            .foregroundStyle(pnlPercentColor)

                        Spacer()

                        Text(pnlValueText)
                            .font(.dmSans(normalize(14), weight: .bold))
                            .foregroundStyle(pnlPercentColor)
                    }
                }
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
                        .foregroundStyle(.yellow)

                    Spacer()

                    Text("$\(formattedPrice(marginUsd))")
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
                        .foregroundStyle(pnlPercentColor)

                    Spacer()

                    Text("$\(formattedPrice(closePrice))")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(pnlPercentColor)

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
                    Text("Closed At")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorPrimary2)

                    Spacer()

                    Text("\(formattedLocalDate(closedAt))")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorPrimary2)
                }

                if isActioned {
                    HStack {
                        Text("Actioned")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextDark)

                        Spacer()

                        Text("")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextDark)
                    }
                }
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.leading, normalizeWidth(10))
            .padding(.trailing, normalizeWidth(13))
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
    VStack{
        OrdersCard()
        TradesCard()
        PositionsCard()
    }
}

/*
 Trades Card -> CoinName ve Close Price, pnlPercent ile aynı renk olacak.
*/
