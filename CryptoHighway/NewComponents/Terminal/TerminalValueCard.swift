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
                        .placeholder {
                            Image(systemName: "cube.box.fill")
                                .resizable()
                                .scaledToFit()
                                .foregroundStyle(.gray.opacity(0.3))
                                .padding(normalize(16))
                        }
                        .resizable()
                        .fade(duration: 0.25)
                        .cacheOriginalImage()
                        .scaledToFit()
                } else {
                    Image("gold_icon")
                        .resizable()
                        .scaledToFit()
                        .padding(normalize(16))
                }
            }
            .frame(width: normalizeWidth(136), height: normalizeWidth(136))
            .opacity(0.12)
            .padding(.vertical, normalizeHeight(30))

            VStack {
                Text(valueText)
                    .font(.inter(28, weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .contentTransition(.numericText())
                
                if isLoading || (estimatedText != nil && !estimatedText!.isEmpty) {
                    let text = (estimatedText == nil || estimatedText!.isEmpty) ? "0000.00 \(quoteUnit)" : "\(formattedPrice(estimatedText))\(quoteUnit)"
                    
                    Text(text)
                        .font(.inter(12, weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .redacted(reason: isLoading ? .placeholder : [])
                        .shimmering(active: isLoading)
                }

                // Apple 3.1.5(a) — simüle değer işareti.
                Text("SIMULATED")
                    .font(.inter(8, weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.35))
                    .padding(.top, normalizeHeight(2))
            }
            .padding(.vertical, normalizeHeight(40))
        }
        .frame(maxWidth: .infinity)
        // 2026-05-04 — Pro/LFA pair-card pattern parite (4 kart standalone).
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.colorBlack.opacity(0.2))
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
