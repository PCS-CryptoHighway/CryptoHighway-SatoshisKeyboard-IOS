//
//  ProCoinCard.swift
//  CryptoHighway
//
//  Pro sayfasında "select coin" kartı — Terminal'deki TerminalMerchantsCard'ın
//  görsel hizasında (sol üst), symbol + canlı fiyat + 24h % değişim. Tap →
//  parent'taki coin select sheet'i açar (action callback).
//

import SwiftUI

struct ProCoinCard: View {
    let symbol: String
    let price: Double
    let dayChangePct: Double
    var action: () -> Void = {}

    private var iconAssetName: String {
        // Crypto symbol → asset adı; eksik olanlar fallback Image yer.
        symbol.uppercased()
    }

    private var changeColor: Color {
        if dayChangePct > 0 { return Color(hex: "2DD4A8") }
        if dayChangePct < 0 { return Color.red.opacity(0.85) }
        return .colorTextMutedDark
    }

    private var changeText: String {
        let sign = dayChangePct >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", dayChangePct))%"
    }

    private var priceText: String {
        guard price > 0 else { return "—" }
        if price >= 1000 {
            return String(format: "$%.0f", price)
        } else if price >= 1 {
            return String(format: "$%.2f", price)
        } else {
            return String(format: "$%.4f", price)
        }
    }

    var body: some View {
        Button(action: action) {
            HStack {
                // Symbol icon — fallback gri daire (asset yoksa)
                Image(iconAssetName)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(
                        width: normalizeWidth(32),
                        height: normalizeWidth(32)
                    )
                    .clipShape(Circle())
                    .background(
                        Circle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(
                                width: normalizeWidth(32),
                                height: normalizeWidth(32)
                            )
                    )

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 0) {
                        Text(symbol.uppercased())
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(.colorTextDark)

                        Image("CaretRight")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(.colorTextMutedDark)
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                    }

                    HStack(spacing: normalizeWidth(6)) {
                        Text(priceText)
                            .font(.system(size: normalize(12), weight: .medium, design: .monospaced))
                            .foregroundStyle(.colorTextMutedDark)
                            .contentTransition(.numericText())

                        Text(changeText)
                            .font(.system(size: normalize(11), weight: .semibold, design: .monospaced))
                            .foregroundStyle(changeColor)
                            .contentTransition(.numericText())
                    }
                }

                Spacer()
            }
            .padding(normalizeWidth(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(.colorBlack.opacity(0.2))
            )
        }
        .buttonStyle(.plain)
    }
}
