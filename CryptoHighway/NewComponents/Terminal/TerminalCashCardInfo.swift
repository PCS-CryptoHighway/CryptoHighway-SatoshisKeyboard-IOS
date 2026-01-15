//
//  TerminalCashCardInfo.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

struct TerminalCashCardInfo: View {
    var body: some View {
        HStack {
            Text("1 GOLD ~ $90,2M")
                .font(.inter(normalize(10), weight: .semibold))
                .foregroundStyle(Color(hex: "FFFFFF"))
            Spacer()
            HStack {
                Image(systemName: "checkmark.square.fill")
                    .resizable()
                    .frame(
                        width: normalizeWidth(15),
                        height: normalizeWidth(15)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(hex: "0E7471"),
                                Color(hex: "32D77E"),
                                Color(hex: "0E7471"),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                Text("Free")
                    .font(.inter(normalize(12), weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(hex: "32D77E"),
                                Color(hex: "FFFFFF"),
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
            .padding(.vertical, normalizeHeight(2.5))
            .padding(.horizontal, normalizeWidth(6.5))
            .background(
                RoundedRectangle(cornerRadius: normalize(5))
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(stops: [
                                .init(
                                    color: Color(hex: "32D77E"),
                                    location: 0.66
                                ),
                                .init(
                                    color: Color(hex: "0E7471"),
                                    location: 1.0
                                ),
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ).opacity(0.25)
                    )
            )
            RoundedRectangle(cornerRadius: normalize(5))
                .frame(
                    width: normalizeWidth(42),
                    height: normalizeHeight(28)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(hex: "000000"),
                            Color(hex: "FFFFFF").opacity(0.25),
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        }
        .padding(.vertical, normalizeHeight(9))
        .padding(.horizontal, normalizeWidth(10))
        .frame(maxWidth: .infinity)
        .background(
            ZStack {
                UnevenRoundedRectangle(
                    topLeadingRadius: 0,
                    bottomLeadingRadius: normalize(12),
                    bottomTrailingRadius: normalize(12),
                    topTrailingRadius: 0
                )
                .fill(Color(hex: "020E14"))
                UnevenRoundedRectangle(
                    topLeadingRadius: 0,
                    bottomLeadingRadius: normalize(12),
                    bottomTrailingRadius: normalize(12),
                    topTrailingRadius: 0
                )
                .stroke(
                    Color(hex: "FFFFFF").opacity(0.05),
                    lineWidth: 0.5
                )
            }
        )
    }
}

#Preview {
    TerminalCashCardInfo()
}
