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
    var rows: [TruePositionRow]        // ⬅️ artık 1–N satır
    var applySignal: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: normalizeWidth(16)) {
                Text("True Position")
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)

                HStack(spacing: 0) {
                    Text(positionName)
                        .font(.dmSans(normalize(14), weight: .regular))
                        .foregroundStyle(.colorPrimary1)

                    Image(imageName)
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(16),
                            height: normalizeWidth(16)
                        )
                        .foregroundStyle(.colorPrimary1)
                }
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.horizontal, normalizeWidth(60))
            .background(
                RoundedRectangle(cornerRadius: normalize(2))
                    .foregroundStyle(.colorSurfaceDark)
            )

            // Satırlar (BTC, ETH, CASH vs.)
            VStack(spacing: normalizeHeight(12)) {
                ForEach(rows) { row in
                    HStack(spacing: normalizeWidth(16)) {
                        Text(row.percentage)
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextDark)

                        Text(row.label)
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextDark)
                    }
                }
            }
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(16))
        }
        .background(
            RoundedRectangle(cornerRadius: normalize(2))
                .foregroundStyle(.colorSurfaceDark.opacity(0.5))
        )
        .overlay(alignment: .bottomTrailing) {
            Button {
                applySignal()
            } label: {
                Image("Play")
                    .resizable()
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )
                    .background {
                        Circle()
                            .frame(
                                width: normalizeWidth(32),
                                height: normalizeWidth(32)
                            )
                            .foregroundStyle(.colorPrimary1)
                    }
                    .padding()
            }
        }
    }
}

#Preview {
    ZStack {
        Color.colorBackgroundDark
            .ignoresSafeArea()

        TruePositionCard(
            positionName: "Bull",
            imageName: "Check",
            rows: [
                TruePositionRow(percentage: "%22", label: "Spot $BTC"),
                TruePositionRow(percentage: "%18", label: "Spot $ETH"),
                TruePositionRow(percentage: "%60", label: "Cash $")
            ]
        )
    }
}
