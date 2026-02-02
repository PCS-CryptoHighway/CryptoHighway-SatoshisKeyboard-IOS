//
//  TerminalValueCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI
import Kingfisher

struct TerminalValueCard: View {
    var valueText: String
    var baseImageUrl: String?
    var estimatedText: String?
    var quoteUnit: String

    var body: some View {
        ZStack {
            if let baseImageUrl, !baseImageUrl.isEmpty {
                KFImage(URL(string: baseImageUrl))
                    .resizable()
                    .fade(duration: 0.25)
                    .cacheOriginalImage()
                    .scaledToFit()
                    .frame(width: normalizeWidth(50), height: normalizeWidth(50))
                    .opacity(0.12)
            }

            VStack {
                Text(valueText)
                    .font(.inter(normalize(26), weight: .bold))
                    .foregroundStyle(Color(hex: "FFFFFF"))
                if let estimatedText, !estimatedText.isEmpty {
                    Text("\(formattedPrice(estimatedText))\(quoteUnit)")
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color(hex: "787D8F"))
                }
            }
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
