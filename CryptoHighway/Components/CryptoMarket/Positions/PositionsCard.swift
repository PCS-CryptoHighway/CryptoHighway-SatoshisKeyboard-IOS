//
//  PositionsCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI

struct PositionsCard: View {
    var coinName: String = "BTCUSDT"
    var leverage: String = "1"
    var side: String = "BULL"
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

    @State private var isExpanded: Bool = false

    @State private var headerTitleColor: Color = .colorTextDark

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
            headerView

            // MARK: - ÜST KISIM (PNL Özeti ve Expand Edilenler)
            VStack(spacing: normalizeHeight(6)) {
                ZStack {

                    LivePriceText(symbol: coinName) { newColor in
                        withAnimation(.easeInOut(duration: 0.2)) {
                            headerTitleColor = newColor
                        }
                    }
                    .onTapGesture {
                        withAnimation(
                            .spring(response: 0.35, dampingFraction: 0.8)
                        ) {
                            isExpanded.toggle()
                        }
                    }
                    .opacity(isExpanded ? 0.0 : 1.0)

                    HStack {
                        Text(pnlPercentText)
                            .font(.dmSans(normalize(14), weight: .bold))
                            .foregroundStyle(pnlPercentColor)

                        Spacer()

                        if isButtonVisible {
                            Button {
                                closePosition()
                            } label: {
                                Text(pnlValueText)
                                    .font(.dmSans(normalize(14), weight: .bold))
                                    .foregroundStyle(pnlPercentColor)
                            }
                        } else {
                            Text(pnlValueText)
                                .font(.dmSans(normalize(14), weight: .bold))
                                .foregroundStyle(pnlPercentColor)
                        }

                    }
                }

                // GİZLENECEK KISIM 1: Size ve Net Value
                if isExpanded {
                    PositionsDataRow(
                        title: "Size",
                        value: "$\(formattedPrice(sizeUsd))"
                    )
                    PositionsDataRow(
                        title: "Net Value",
                        value: "$\(formattedPrice(marginUsd))",
                        valueColor: .yellow
                    )
                }
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.leading, normalizeWidth(10))
            .padding(.trailing, normalizeWidth(13))
            .background(cardBackground)

            // MARK: - ALT KISIM (Tamamen Gizlenecek Blok)
            if isExpanded {
                VStack(spacing: normalizeHeight(6)) {

                    PositionsDataRow(
                        title: "Entry Price",
                        value: "$\(formattedPrice(entryPrice))"
                    )

                    HStack {
                        Text("Current Price")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(pnlPercentColor)

                        Spacer()

                        // Dinamik Fiyat Bileşeni
                        LivePriceText(
                            symbol: coinName,
                            font: .dmSans(normalize(12), weight: .medium),
                            forcedColor: pnlPercentColor
                        )
                    }

                    PositionsDataRow(
                        title: "Liq. Price",
                        value: "$\(formattedPrice(liquidationPrice))",
                        valueColor: .colorPrimary2
                    )

                    if isActioned {
                        PositionsDataRow(title: "Actioned", value: "")
                    }

                    if isButtonVisible {
                        actionButtonsRow
                    }
                }
                .padding(.vertical, normalizeHeight(6))
                .padding(.leading, normalizeWidth(10))
                .padding(.trailing, normalizeWidth(13))
                .background(
                    Rectangle()
                        .foregroundStyle(.colorSurfaceDark3)
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
    }

    private var headerView: some View {
        ZStack {
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
            } label: {
                Text(side)
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(sideColor)
            }

            HStack {
                Text("\(prettySymbol(coinName)) \(leverage)")
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8))
                    {
                        isExpanded.toggle()
                    }
                } label: {
                    Image("CaretDown")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(12),
                            height: normalizeWidth(12)
                        )
                        .foregroundStyle(.colorTextDark)
                        .rotationEffect(.degrees(isExpanded ? 90 : -90))
                }
                .padding(.trailing, normalizeWidth(18))
            }
        }
        .padding(.vertical, normalizeHeight(6))
        .padding(.horizontal, normalizeWidth(10))
        .background(
            Rectangle()
                .foregroundStyle(.colorSurfaceDark)
        )
    }

    private var actionButtonsRow: some View {
        ZStack {
            PositionActionButton(title: "TP / SL", isPrimary: false) {
                tpSl()
            }

            HStack {
                Spacer()

                PositionActionButton(title: " Realize PNL ") {
                    closePosition()
                }
                .contentShape(Rectangle())
                .onTapGesture { closePosition() }
            }
        }
        .padding(.top, normalizeHeight(10))
    }

    private var cardBackground: some View {
        ZStack(alignment: .bottom) {
            Rectangle()
                .foregroundStyle(.colorSurfaceDark3)

        }
    }
}

#Preview {
    VStack {
        PositionsCard(isButtonVisible: true)
    }
    .background(Color.black)
}

/*
 Current Price label'ı ile pnlPercent aynı renk olacak
 Coin name ile binance current price aynı olacak.
*/
