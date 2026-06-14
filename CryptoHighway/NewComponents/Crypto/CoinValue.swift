//
//  CoinValue.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI

struct CoinValue: View {
    let price: Double
    let change: Double
    let changePct: Double
    let high24: Double
    let low24: Double
    let vol24: Double

    private var isPositive: Bool { change >= 0 }
    private var changeColor: Color { isPositive ? .colorPrimary1 : .colorError }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(6)) {
                    Text(formatPrice(price))
                        .font(.inter(normalize(30), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .contentTransition(.numericText())
                        .animation(.easeInOut(duration: 0.3), value: price)

                    // Apple 3.1.5(a) — her simüle fiyat yüzeyi açıkça işaretli.
                    Text("SIMULATED")
                        .font(.system(size: normalize(8), weight: .bold, design: .rounded))
                        .tracking(1)
                        .foregroundStyle(.colorTextDark.opacity(0.45))
                        .padding(.horizontal, normalizeWidth(5))
                        .padding(.vertical, normalizeHeight(2))
                        .background(
                            Capsule().fill(.colorTextDark.opacity(0.10))
                        )
                }

                HStack {
                    Text(change == 0 ? "$-" : "\(isPositive ? "+" : "")\(formatPrice(change))")
                        .font(.inter(normalize(13), weight: .regular))
                        .foregroundStyle(changeColor)
                        .contentTransition(.numericText())
                        .animation(.easeInOut(duration: 0.3), value: change)

                    Text(changePct == 0 ? "$-" : String(format: "%@%.2f%%", isPositive ? "+" : "", changePct))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(changeColor)
                        .padding(.vertical, normalizeHeight(2))
                        .padding(.horizontal, normalizeWidth(4))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(changeColor.opacity(0.1))
                        )
                        .contentTransition(.numericText())
                        .animation(.easeInOut(duration: 0.3), value: changePct)
                }
            }

            Spacer()

            HStack {
                VStack(alignment: .leading) {
                    Text("24h Vol")
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                    Text("24h High")
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                    Text("24h Low")
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                }
                .padding(.trailing, normalizeWidth(8))

                VStack(alignment: .trailing) {
                    Text(formatVol(vol24))
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                    Text(formatPrice(high24))
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                    Text(formatPrice(low24))
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }
            }
        }
    }

    private func formatPrice(_ value: Double) -> String {
        guard value != 0 else { return "$-" }
        let decimals: Int
        if value >= 1 { decimals = 2 }
        else if value >= 0.01 { decimals = 4 }
        else { decimals = 6 }
        let formatted = String(format: "$%.\(decimals)f", value)
        return formatted.replacingOccurrences(of: ".", with: ",")
    }

    private func formatVol(_ value: Double) -> String {
        guard value != 0 else { return "$-" }
        let formatted: String
        switch value {
        case 1_000_000_000...: formatted = String(format: "$%.1fB", value / 1_000_000_000)
        case 1_000_000...:     formatted = String(format: "$%.0fM", value / 1_000_000)
        case 1_000...:         formatted = String(format: "$%.0fK", value / 1_000)
        default:               formatted = String(format: "$%.0f", value)
        }
        return formatted.replacingOccurrences(of: ".", with: ",")
    }
}

#Preview {
    ZStack {
        Color.colorTabBar.ignoresSafeArea()
        CoinValue(price: 90.18, change: 2.18, changePct: 2.53, high24: 90.27, low24: 82.35, vol24: 237_000_000)
            .padding(.horizontal, 16)
    }
}
