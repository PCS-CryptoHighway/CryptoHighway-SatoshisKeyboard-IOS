//
//  PositionCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 30.09.2025.
//

import SwiftUI

struct TruePositionRow: Identifiable {
    let id = UUID()
    let percentage: String
    let label: String
}

struct TruePositionCard: View {
    var positionName: String
    var imageName: String
    var rows: [TruePositionRow]
    var description: String
    var applySignal: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: normalizeWidth(16)) {
                Text("True Position")
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Spacer()
                
                Button {
                    applySignal()
                } label: {
                    HStack {
                        
                        Text("Execute")
                            .font(.inter(normalize(16), weight: .medium))
                            .foregroundStyle(.colorBlack)
                        Image("Play")
                            .resizable()
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                          
                        
                        
                    }
                    .padding(.vertical, normalizeHeight(12))
                    .padding(.horizontal, normalizeWidth(12))
                    .background {
                        RoundedRectangle(cornerRadius: normalize(100))
                            .foregroundStyle(.brand)
                    }
                }
            }
            
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.colorTextDark.opacity(0.1))
                .padding(.vertical, normalizeHeight(12))

            // Satırlar (BTC, ETH, CASH vs.)
            Grid(alignment: .leading, horizontalSpacing: normalizeWidth(16), verticalSpacing: normalizeHeight(12)) {
                ForEach(rows) { row in
                    GridRow {
                        Text(row.percentage)
                            .font(.inter(normalize(11), weight: .bold))
                            .foregroundStyle(.colorTextDark)

                        Text(row.label)
                            .font(.inter(normalize(11), weight: .bold))
                            .foregroundStyle(.brand)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.colorTextDark.opacity(0.1))
                .padding(.vertical, normalizeHeight(12))
            
            HStack {
                Image("checkGreen")
                    .resizable()
                    .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                Text(description)
                    .font(.inter(normalize(11), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                Spacer()
            }
        }
        .padding(.vertical, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .foregroundStyle(.colorBlack.opacity(0.2))
        )
    }
}

#Preview {
    ZStack {
        Color.colorTabBar.ignoresSafeArea()

        TruePositionCard(
            positionName: "Bull",
            imageName: "Check",
            rows: [
                TruePositionRow(percentage: "%22", label: "Spot $BTC"),
                TruePositionRow(percentage: "%18", label: "Spot $ETH"),
                TruePositionRow(percentage: "%60", label: "Cash $")
            ],
            description: "Signal Description"
        )
    }
}
