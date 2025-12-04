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
    var isButtonVisible: Bool = true
    var tpSl: () -> Void = {}
    var closePosition: () -> Void = {}
    var body: some View {
        VStack(spacing: 0) {
            headerView

            VStack(spacing: normalizeHeight(6)) {

                PositionsDataRow(
                    title: "Size",
                    value: "$\(formattedPrice(sizeUsd))"
                )
                PositionsDataRow(
                    title: "Net Value",
                    value: "$\(formattedPrice(marginUsd))"
                )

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
            .background(cardBackground)

            VStack(spacing: normalizeHeight(6)) {

                PositionsDataRow(
                    title: "Entry Price",
                    value: "$\(formattedPrice(entryPrice))"
                )

                PositionsDataRow(
                    title: "Current Price",
                    value: "$\(currentPrice)"
                )

                PositionsDataRow(title: "Liq. Price", value: "$118.049,04")

                if isButtonVisible {
                    actionButtonsRow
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

    private var headerView: some View {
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
    }

    private var pnlRowView: some View {
        HStack {
            Text("PNL")
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextDark)
            Spacer()

            let isLoss = pnlUsd.hasPrefix("-")
            let sign = isLoss ? "-" : "+"
            let color: Color = isLoss ? .colorError : .colorPrimary1  // Renk mantığınıza göre

            Text("$\(sign)\(formattedPrice(pnlUsd))")
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextDark)

            // Yüzde kısmı
            // Hesaplamalar view içinde değil ViewModel'de yapılmalı ama burada bırakıyorum
            Text(
                "(\(sign)\(String(format: "%.2f", pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd)))%)"
            )
            .font(.dmSans(normalize(8), weight: .medium))
            .foregroundStyle(color)
        }
    }

    private var actionButtonsRow: some View {
        HStack {
            PositionActionButton(title: "Edit Collateral") {
                // Action
            }
            .opacity(0)  // Feature flag

            Spacer()

            PositionActionButton(title: "TP / SL", isPrimary: false) {
                tpSl()
            }

            Spacer()

            PositionActionButton(title: "Close Position") {
                closePosition()
            }
            .padding(.trailing, -normalizeWidth(20))
        }
        .padding(.top, normalizeHeight(10))
    }

    private var cardBackground: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: normalize(2))
                .foregroundStyle(.colorSurfaceDark3)
            Rectangle()
                .fill(Color.colorTextDark)
                .frame(height: 0.5)
                .padding(.horizontal, 2)
        }
    }
}

#Preview {
    PositionsCard(isButtonVisible: false)
}
