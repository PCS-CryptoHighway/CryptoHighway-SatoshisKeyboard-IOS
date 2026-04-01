import SwiftUI

struct LiveFeedView: View {
    let trades: [AggTrade]
    let symbol: String  // e.g. "SOL"

    var body: some View {
        VStack(spacing: normalizeHeight(6)) {
            // Header
            HStack(spacing: 0) {
                Text("Time")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("Price")
                    .frame(maxWidth: .infinity, alignment: .center)
                Text("Volume")
                    .frame(maxWidth: .infinity, alignment: .center)
                Text(symbol)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .font(.inter(normalize(11), weight: .regular))
            .foregroundStyle(.colorTextDark.opacity(0.4))
            .padding(.bottom, normalizeHeight(2))

            ForEach(trades) { trade in
                tradeRow(trade)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    @ViewBuilder
    private func tradeRow(_ trade: AggTrade) -> some View {
        let color: Color = trade.isBuy ? .colorPrimary1 : .colorError
        let label = trade.isBuy ? "B" : "S"
        let elapsed = elapsedString(since: trade.time)

        HStack(spacing: 0) {
            // Time + B/S badge
            HStack(spacing: normalizeWidth(4)) {
                Text(elapsed)
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                Text(label)
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(color)
                    .padding(.horizontal, normalizeWidth(4))
                    .padding(.vertical, normalizeHeight(2))
                    .background(Circle().foregroundStyle(color.opacity(0.1)))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Price
            Text(formatPrice(trade.price))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, alignment: .center)

            // Volume (USDT)
            Text(formatShort(trade.quoteQty))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, alignment: .center)

            // Qty (coin adet)
            Text(formatQty(trade.qty))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    // MARK: - Helpers

    private func elapsedString(since time: TimeInterval) -> String {
        let diff = Int(Date().timeIntervalSince1970 - time)
        if diff < 60  { return "\(diff)s" }
        if diff < 3600 { return "\(diff / 60)m" }
        return "\(diff / 3600)h"
    }

    private func formatPrice(_ value: Double) -> String {
        let decimals: Int
        if value >= 1000 { decimals = 1 }
        else if value >= 1 { decimals = 2 }
        else if value >= 0.01 { decimals = 4 }
        else { decimals = 6 }
        return "$\(String(format: "%.\(decimals)f", value))"
    }

    private func formatShort(_ value: Double) -> String {
        switch value {
        case 1_000_000...: return String(format: "$%.1fM", value / 1_000_000)
        case 1_000...:     return String(format: "$%.1fK", value / 1_000)
        default:           return String(format: "$%.0f", value)
        }
    }

    private func formatQty(_ value: Double) -> String {
        if value >= 1_000 { return String(format: "%.0f", value) }
        if value >= 1     { return String(format: "%.2f", value) }
        return String(format: "%.4f", value)
    }
}
