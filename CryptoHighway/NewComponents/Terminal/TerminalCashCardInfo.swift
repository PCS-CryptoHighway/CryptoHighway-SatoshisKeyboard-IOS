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
            Text("1 GOLD ~ $10")
                .font(.inter(normalize(10), weight: .semibold))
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
        .padding(.vertical, normalizeHeight(10))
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
