import SwiftUI

struct TerminalCashCardInfo: View {
    var pair: PairData?
    var snapshot: PairSnapshotData?
    var isBuyMode: Bool
    var isTimeTab: Bool = false
    var isButton: Bool = false
    var overridePriceText: String? = nil
    var onTap: (() -> Void)? = nil

    // MARK: - Derived Values

    private var lastPriceText: String {
        if let overridePriceText {  
            return overridePriceText
        }
        if let pair,
            let snapshot,
            snapshot.tradePairId == pair.id
        {
            return snapshot.lastPrice
        }
        if let pair {
            return pair.lastPrice ?? ""
        }
        return "-"
    }

    private var baseName: String {
        pair?.baseItemName ?? "-"
    }

    /// - USD ise "USD"
    /// - Değilse item adı (örn. Gold) – varsa quoteItemName, yoksa quoteAsset
    private var quoteAsset: String {
        guard let pair else { return "USD" }
        if pair.quoteAsset == "USD" {
            return "USD"
        }
        return pair.quoteItemName ?? pair.quoteAsset
    }

    /// HStack içinde gösterilecek final metin
    private var infoText: String {
        let formatted = formattedPrice(lastPriceText)

        if isTimeTab {
            // Time tab'inde Buy/Sell When...
            if isBuyMode {
                // Buy Mode
                if quoteAsset == "USD" {
                    return "Buy When \(formatted)\(quoteAsset)"
                } else {
                    return "Buy When \(formatted)\(quoteAsset)"
                }
            } else {
                // Sell Mode
                if quoteAsset == "USD" {
                    return "Sell When \(formatted)\(quoteAsset)"
                } else {
                    return "Sell When \(formatted)\(quoteAsset)"
                }
            }
        } else {
            // Time değilken her zaman klasik oran
            return "1 \(baseName) ~ \(formatted) \(quoteAsset)"
        }
    }

    // MARK: - View Pieces

    @ViewBuilder
    private var content: some View {
        HStack {
            Spacer()
            VStack(spacing: 2) {
                Text(infoText)
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.colorPrimary1, .colorTextDark],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
            Spacer()
        }
        .padding(.vertical, normalizeHeight(10))
        .frame(maxWidth: .infinity)
        .background(backgroundView)
    }

    private var backgroundView: some View {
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
    }

    // MARK: - Body

    var body: some View {
        if isButton, let onTap {
            Button(action: onTap) {
                content
            }
            .buttonStyle(.plain)
        } else {
            content
        }
    }
}
