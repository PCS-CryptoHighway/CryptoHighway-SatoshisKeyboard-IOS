//
//  TerminalCashCardInfo.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

struct TerminalCashCardInfo: View {
    var pair: PairData?
    var snapshot: PairSnapshotData?

    private var lastPriceText: String {
        if let pair,
           let snapshot,
           snapshot.tradePairId == pair.id {
            return snapshot.lastPrice
        }
        if let pair {
            return pair.lastPrice ?? ""
        }
        return "-"
    }

    /// Soldaki "1 ..." kısmı: her zaman base item
    private var baseName: String {
        return pair?.baseItemName ?? "-"
    }

    /// Sağ tarafta gösterilen asset:
    /// - Quote asset USD ise: "USD"
    /// - Değilse: item adı (örn. Gold) – varsa quoteItemName, yoksa quoteAsset
    private var quoteAsset: String {
        guard let pair else { return "USD" }
        if pair.quoteAsset == "USD" {
            return "USD"
        }
        return pair.quoteItemName ?? pair.quoteAsset
    }

    var body: some View {
        HStack {
            Spacer()
            VStack(spacing: 2) {
                Text(
                    "1 \(baseName) ~ \(formattedPrice(lastPriceText)) \(quoteAsset)"
                )
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(LinearGradient(colors: [.colorPrimary1, .colorTextDark], startPoint: .leading, endPoint: .trailing))
            }
            Spacer()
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
