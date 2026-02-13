//
//  TerminalValueCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import Kingfisher
import SwiftUI

struct TerminalValueCard: View {
    var valueText: String
    var baseImageUrl: String?
    var estimatedText: String?
    var quoteUnit: String
    var isLoading: Bool = false

    var body: some View {
        ZStack {
            Group {
                if let baseImageUrl, !baseImageUrl.isEmpty {
                    KFImage(URL(string: baseImageUrl))
                        .resizable()
                        .fade(duration: 0.25)
                        .cacheOriginalImage()
                        .scaledToFit()

                } else {
                    Color.clear
                }
            }
            .frame(width: normalizeWidth(136), height: normalizeWidth(136))
            .opacity(0.12)
            .padding(.vertical, normalizeHeight(30))

            VStack {
                Text(valueText)
                    .font(.inter(28, weight: .bold))
                    .foregroundStyle(Color(hex: "FFFFFF"))
                
                if isLoading || (estimatedText != nil && !estimatedText!.isEmpty) {
                    let text = (estimatedText == nil || estimatedText!.isEmpty) ? "0000.00 \(quoteUnit)" : "\(formattedPrice(estimatedText))\(quoteUnit)"
                    
                    Text(text)
                        .font(.inter(12, weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .redacted(reason: isLoading ? .placeholder : [])
                        .shimmering(active: isLoading)
                }
            }
            .padding(.vertical, normalizeHeight(40))
        }
        .frame(maxWidth: .infinity)
        .background(
            ZStack {
                UnevenRoundedRectangle(
                    topLeadingRadius: 0,
                    bottomLeadingRadius: 12,
                    bottomTrailingRadius: 12,
                    topTrailingRadius: 0
                )
                .fill(Color(hex: "020E14"))

                UnevenRoundedRectangle(
                    topLeadingRadius: 0,
                    bottomLeadingRadius: 12,
                    bottomTrailingRadius: 12,
                    topTrailingRadius: 0
                )
                .fill(Color(hex: "020E14"))
            }
        )
    }
    }


#Preview {
    TerminalValueCard(
        valueText: "123",
        baseImageUrl: "",
        estimatedText: "123",
        quoteUnit: "USD"
    )
}
