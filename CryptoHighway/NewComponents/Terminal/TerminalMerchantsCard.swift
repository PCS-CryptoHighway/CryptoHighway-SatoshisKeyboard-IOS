//
//  TerminalMerchantsCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

struct TerminalMerchantsCard: View {
    var body: some View {
        Button(action: {}) {
            HStack {
                Circle()
                    .foregroundStyle(Color(hex: "0E7471"))
                    .frame(width: normalizeWidth(32), height: normalizeWidth(32))
                
                VStack(alignment: .leading) {
                    HStack(spacing: 0) {
                        Text("GOLD")
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(Color(hex: "FFFFFF"))
                        
                        Image("CaretRight")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(.colorTextMutedDark)
                            .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                    }
                    
                    HStack {
                        Image("Wallet")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(.colorTextMutedDark)
                            .frame(width: normalizeWidth(10), height: normalizeWidth(10))
                        
                        Text("1234")
                            .font(.inter(normalize(11), weight: .regular))
                            .foregroundStyle(Color(hex: "FFFFFF"))
                    }
                }
                Spacer()
            }
            .padding(.vertical, normalizeHeight(12))
            .padding(.horizontal, normalizeHeight(16))
            .background(
                ZStack {
                    UnevenRoundedRectangle(
                        topLeadingRadius: normalize(12),
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: normalize(12)
                    )
                    .fill(Color(hex: "020E14"))
                    
                    UnevenRoundedRectangle(
                        topLeadingRadius: normalize(12),
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: normalize(12)
                    )
                    .stroke(Color(hex: "FFFFFF").opacity(0.05), lineWidth: 0.5)
                }
            )
        }
    }
}
