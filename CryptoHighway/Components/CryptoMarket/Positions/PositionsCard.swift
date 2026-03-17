//
//  PositionsCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI
import Kingfisher

struct PositionsCard: View {
    var coinName: String = "BTCUSDT"
    var leverage: Int = 1
    var side: String = "Long"
    var sideColor: Color = .colorPrimary1
    var sizeUsd: String = "2381.52"
    var marginUsd: String = "2381.52"
    var pnlUsd: String = "999.16"
    var entryPrice: String = "114300.01"
    var liquidationPrice: String = "118000"
    var isButtonVisible: Bool = true
    var isActioned: Bool = false
    var tpSl: () -> Void = {}
    var closePosition: () -> Void = {}

    @ObservedObject private var store = PriceStore.shared

    private var isLoss: Bool {
        pnlUsd.hasPrefix("-")
    }

    private var pnlValueText: String {
        return "$\(formatToShortNumber(pnlUsd))"
    }

    private var pnlPercentText: String {
        let percent = pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd)
        return String(format: "%.2f%%", percent)
    }

    private var pnlPercentColor: Color {
        isLoss ? .colorError : .colorPrimary1
    }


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

                    Text("Entry / Mark Price")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(12))

                    Text("$\(formattedPrice(entryPrice))")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(.colorTextDark)

                    Text("Size")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(12))

                    Text("$\(formattedPrice(sizeUsd))")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.6))

                }
                .padding(.top, normalizeHeight(16))

                Spacer()

                VStack(alignment: .trailing) {
                    Text("PnL")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))

                    HStack {
                        Text("\(pnlValueText)")
                            .font(.inter(normalize(11), weight: .semibold))
                            .foregroundStyle(pnlPercentColor)

                        Text("\(pnlPercentText)")
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(pnlPercentColor)
                            .padding(.vertical, normalizeHeight(1.5))
                            .padding(.horizontal, normalizeWidth(4))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(6))
                                    .foregroundStyle(
                                        pnlPercentColor.opacity(0.1)
                                    )
                            )
                    }

                    Text("Liq. Price")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(12))

                    Text("\(formattedPrice(liquidationPrice))")
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(Color(hex: "FF8900"))

                    Text("")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(12))

                    Text("")
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                }
            }

            HStack {
                Spacer()
                //MARK: Manage Collateral
//                Button {
//                    //
//                } label: {
//                    Text("Manage Collateral")
//                        .font(.inter(normalize(10), weight: .medium))
//                        .foregroundStyle(.colorTextDark)
//                        .padding(.vertical, normalizeHeight(6))
//                        .padding(.horizontal, normalizeWidth(8))
//                        .background(
//                            RoundedRectangle(cornerRadius: normalize(8))
//                                .foregroundStyle(.colorTextDark.opacity(0.1))
//                        )
//                }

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

                Button {
                    hapticFeedback()
                    closePosition()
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
            }
            .padding(.top, normalizeHeight(16))
        }
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .foregroundStyle(Color(hex: "001E2B"))
        )
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
    }

}

#Preview {
    ZStack {
        Color.colorTabBar
            .ignoresSafeArea()

        PositionsCard(isButtonVisible: true)
            .environmentObject(PriceStore.shared)
    }
}
