//
//  PositionsCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI

struct PositionsCard: View {
    var coinName: String = "PEPEUSDT"
    var leverage: String = "1"
    var side: String = "BULL"
    var sideColor: Color = .colorPrimary1
    var sizeUsd: String = "2381.52"
    var marginUsd: String = "2381.52"
    var pnlUsd: String = "999.16"
    var entryPrice: String = "114300.01"
    var currentPrice: String = "118000"
    var liquidationPrice: String = "118000"
    var isButtonVisible: Bool = true
    var isActioned: Bool = false
    var tpSl: () -> Void = {}
    var closePosition: () -> Void = {}

    private var isLoss: Bool {
        pnlUsd.hasPrefix("-")
    }

    private var pnlValueText: String {
        let sign = isLoss ? "-" : "+"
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

                PositionsDataRow(
                    title: "Liq. Price",
                    value: "$\(formattedPrice(liquidationPrice))"
                )
                
                if isActioned{
                    PositionsDataRow(title: "Actioned", value: "")
                }

                if isButtonVisible {
                    actionButtonsRow
                }
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.leading, normalizeWidth(10))
            .padding(.trailing, normalizeWidth(30))
            .background(
                Rectangle()
                    .foregroundStyle(.colorSurfaceDark3)
            )

        }
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
    }

    private var headerView: some View {
        ZStack {
            Text(side)
                .font(.dmSans(normalize(14), weight: .bold))
                .foregroundStyle(sideColor)
            
            HStack{
                Text(prettySymbol(coinName))
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                
                Spacer()
                
                HStack {
                    Text(pnlValueText)
                        .font(.dmSans(normalize(14), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                    Text(pnlPercentText)
                        .font(.dmSans(normalize(14), weight: .bold))
                        .foregroundStyle(pnlPercentColor)
                }
            }
        }
        .padding(.vertical, normalizeHeight(6))
        .padding(.horizontal, normalizeWidth(10))
        .background(
            Rectangle()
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

            Text(
                "(\(sign)\(String(format: "%.2f", pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd)))%)"
            )
            .font(.dmSans(normalize(8), weight: .medium))
            .foregroundStyle(color)
        }
    }

    private var actionButtonsRow: some View {
        ZStack{
                PositionActionButton(title: "TP / SL", isPrimary: false) {
                    tpSl()
                }
                .offset(x: normalizeWidth(10))

                HStack {
                    Text("\(leverage)")
                        .font(.dmSans(normalize(25), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                    
                    Spacer()
                    
                    PositionActionButton(title: "Close Position") {
                        closePosition()
                    }
                    .padding(.horizontal, 20)
                    .contentShape(Rectangle())
                    .onTapGesture {closePosition()}
                    .padding(.trailing, -normalizeWidth(40))
                }
            }
            .padding(.top, normalizeHeight(10))
        }

    private var cardBackground: some View {
        ZStack(alignment: .bottom) {
            Rectangle()
                .foregroundStyle(.colorSurfaceDark3)
            Rectangle()
                .fill(Color.colorTextDark)
                .frame(height: 0.5)
        }
    }
}

#Preview {
    PositionsCard(isButtonVisible: true)
}
