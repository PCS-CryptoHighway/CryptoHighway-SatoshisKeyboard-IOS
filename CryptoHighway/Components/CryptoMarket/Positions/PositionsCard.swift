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
    
    @ObservedObject private var store = PriceStore.shared
    
    private var headerTitleColor: Color {
        let uppercased = coinName.uppercased()
        let normalizedSymbol = uppercased.hasSuffix("USDT") ? uppercased : "\(uppercased)USDT"
        
        let direction = store.tickers[normalizedSymbol]?.direction ?? .neutral
        return direction.color
    }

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
                .zIndex(2)

            VStack(spacing: 0) {

                pnlSummaryView
                    .zIndex(1)

                if isExpanded {
                    expandedDetailsView
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .zIndex(0)
                }
            }
            .background(
                Rectangle()
                    .foregroundStyle(.colorSurfaceDark3)
            )
            .clipped()  // Animasyonun taşmasını engeller
            .contentShape(Rectangle())
        }
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - Header View
    private var headerView: some View {
        ZStack {
            // Sol Taraf: Side (BULL/BEAR) - Tıklanınca açılır/kapanır
            Button {
                toggleExpand()
            } label: {
                Text(side)
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(sideColor)
            }
            .buttonStyle(.plain)

            
            HStack {
              
                Text("\(prettySymbol(coinName)) \(leverage)")
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(headerTitleColor)
                    .animation(
                        .easeInOut(duration: 0.2),
                        value: headerTitleColor
                    )

                Spacer()

                Button {
                    toggleExpand()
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
                        .frame(width: normalizeWidth(40), alignment: .center)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.trailing, normalizeWidth(4))
            }
        }
        .padding(.vertical, normalizeHeight(6))
        .padding(.horizontal, normalizeWidth(10))
        .background(
            Rectangle()
                .foregroundStyle(.colorSurfaceDark)
        )
    }

    // MARK: - Summary View (PNL Row)
    private var pnlSummaryView: some View {
        ZStack {
            // KATMAN 1: Tam Ortadaki Yüzde Yazısı
            Text(pnlPercentText)
                .font(.dmSans(normalize(14), weight: .bold))
                .foregroundStyle(pnlPercentColor)

            // KATMAN 2: Sol ve Sağ Taraftaki Elemanlar
            HStack {

                // SOL: Live Price
                LivePriceText(symbol: coinName)
                .font(.dmSans(normalize(14), weight: .bold))
                .contentShape(Rectangle())
                .onTapGesture { toggleExpand() }

                Spacer()

                // SAĞ: PNL Değeri veya Buton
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
        .padding(.vertical, normalizeHeight(6))
        .padding(.leading, normalizeWidth(10))
        .padding(.trailing, normalizeWidth(13))
        .background(.colorSurfaceDark3)
    }

    // MARK: - Expanded Details View
    private var expandedDetailsView: some View {
        VStack(spacing: normalizeHeight(6)) {

            // 1. Size & Net Value
            PositionsDataRow(
                title: "Size",
                value: "$\(formattedPrice(sizeUsd))"
            )
            PositionsDataRow(
                title: "Net Value",
                value: "$\(formattedPrice(marginUsd))",
                valueColor: .yellow
            )

            // 2. Entry Price
            PositionsDataRow(
                title: "Entry Price",
                value: "$\(formattedPrice(entryPrice))"
            )

            // 3. Current Price Row (İstenilen renk eşleşmesi)
            HStack {
                Text("Current Price")
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(pnlPercentColor)  // Label rengi PNL rengiyle aynı

                Spacer()

                // Dinamik Fiyat Bileşeni - Rengi PNL rengine zorladık
                LivePriceText(
                    symbol: coinName,
                    font: .dmSans(normalize(12), weight: .medium),
                    forcedColor: pnlPercentColor
                )
            }

            // 4. Liquidation Price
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
        .padding(.bottom, normalizeHeight(12))  // Alt boşluk
        .padding(.top, normalizeHeight(2))
        .padding(.horizontal, normalizeWidth(10))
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
            }
        }
        .padding(.top, normalizeHeight(6))
    }

    private func toggleExpand() {
        withAnimation(
            .spring(response: 0.4, dampingFraction: 0.7, blendDuration: 0)
        ) {
            isExpanded.toggle()
        }
    }
}

#Preview {
    VStack {
        PositionsCard(isButtonVisible: true)
            .environmentObject(PriceStore.shared)  // LivePriceText için gerekli olabilir
    }
    .padding()
    .background(Color.black)
}
