//
//  TerminalValueCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

struct TerminalValueCard: View {
    var body: some View {
        VStack {
            Text("34000")
                .font(.inter(normalize(26), weight: .bold))
                .foregroundStyle(Color(hex: "FFFFFF"))
            Text("~3400GOLD")
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(Color(hex: "787D8F"))
        }
        .padding(.vertical, normalizeHeight(75))
        .frame(maxWidth: .infinity)
        .background(
            ZStack {
                UnevenRoundedRectangle(
                    topLeadingRadius: normalize(0),
                    bottomLeadingRadius: normalize(12),
                    bottomTrailingRadius: normalize(12),
                    topTrailingRadius: normalize(0)
                )
                .fill(Color(hex: "020E14"))
                
                UnevenRoundedRectangle(
                    topLeadingRadius: normalize(0),
                    bottomLeadingRadius: normalize(12),
                    bottomTrailingRadius: normalize(12),
                    topTrailingRadius: normalize(0)
                )
                .stroke(Color(hex: "FFFFFF").opacity(0.05), lineWidth: 0.5)
            }
        )
    }
}
