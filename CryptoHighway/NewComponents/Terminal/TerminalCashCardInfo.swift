import SwiftUI

struct TerminalCashCardInfo: View {
    var pair: PairData?
    var snapshot: PairSnapshotData?
    @State private var isMarketMode: Bool = true
    var overridePriceText: String? = nil
    var onMarketTap: () -> Void = {}
    var onMarketModeSelected: (() -> Void)? = nil
    var onSetTap: (() -> Void)
    var isLoading: Bool = false
    var lastTimerTriggerDate: Date
    /// Plan §28 dönüşümü:
    ///   BUY mode  → sadece **Market** seçeneği (en ucuz cascading fill)
    ///   SELL mode → sadece **Limit** seçeneği (kullanıcı kendi fiyatını koyar)
    /// Diğer order tipleri silinmedi — UI'dan gizlendi (transform).
    var isBuyMode: Bool = true

    // MARK: - Derived Values

    private var lastPriceText: String {
        if let overridePriceText {
            return overridePriceText
        }
        if let pair,
            let snapshot,
            snapshot.tradePairId == pair.id
        {
            return snapshot.lastPrice ?? "0"
        }
        if let pair {
            return pair.lastPrice ?? ""
        }
        return "-"
    }

    private var baseName: String {
        pair?.baseItemName ?? "-"
    }

    private var quoteAsset: String {
        guard let pair else { return "USD" }
        if pair.quoteAsset == "USD" {
            return "USD"
        }
        return pair.quoteItemName ?? pair.quoteAsset
    }

    // MARK: - View Pieces

    @ViewBuilder
    private var content: some View {
        VStack {
            // BUY mode → sadece Market satırı (Limit gizli, "transform" prensibi)
            if isBuyMode {
                marketRow
            } else {
                // SELL mode → sadece Limit satırı (Market gizli)
                limitRow
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(10))
        .frame(maxWidth: .infinity)
        .background(backgroundView)
    }

    /// BUY mode için Market Price satırı — tek seçenek olarak.
    private var marketRow: some View {
        HStack(spacing: normalizeWidth(8)) {
            HStack {
                Image("checkGreen")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )
                    .foregroundStyle(.brand)

                Text("Market Price")
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark)
            }

            Spacer()

            Button {
                hapticFeedback()
                onMarketTap()
            } label: {
                TimerProgressView(
                    triggerDate: lastTimerTriggerDate,
                    duration: 5.0,
                    color: .white,
                    lineWidth: 2
                )
                .frame(width: normalizeWidth(16), height: normalizeWidth(16))

                HStack(spacing: 0) {
                    if isLoading {
                        Text("Loading price information...")
                            .font(.inter(12, weight: .regular))
                            .foregroundStyle(.white.opacity(0.3))
                    } else {
                        Text(
                            "1 \(baseName) = \(formattedPrice(lastPriceText)) \(quoteAsset)"
                        )
                        .font(.inter(12, weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    }
                }
                .redacted(reason: isLoading ? .placeholder : [])
                .shimmering(active: isLoading)
            }
        }
    }

    /// SELL mode için Limit Price satırı — tek seçenek olarak (kullanıcı kendi fiyatını koyar).
    private var limitRow: some View {
        HStack {
            HStack {
                Image("checkGreen")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )
                    .foregroundStyle(.brand)

                Text("Limit Price")
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark)
            }

            Spacer()

            Button {
                hapticFeedback()
                onSetTap()
            } label: {
                HStack {
                    Text("Set")
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.6))

                    Image("CaretRight")
                        .resizable()
                        .frame(
                            width: normalizeWidth(12),
                            height: normalizeWidth(12)
                        )
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                }
            }
        }
    }

    private var backgroundView: some View {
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
    }

    // MARK: - Body

    var body: some View {

        content

    }
}

#Preview {
    let pair = PairData(
        id: "pair-1",
        baseItemId: "btc",
        baseItemName: "BTC",
        baseItemImageUrl: "",
        quoteAsset: "USD",
        quoteItemId: nil,
        quoteItemName: nil,
        quoteItemImageUrl: nil,
        status: "ACTIVE",
        minQuantity: 1,
        lastPrice: "96000",
        volume24h: "1200000",
        priceChange24h: "2.5",
        high24h: "97500",
        low24h: "94000"
    )

    VStack(spacing: 16) {
        // Normal tab - buy mode
        TerminalCashCardInfo(
            pair: pair,
            snapshot: nil,
            onSetTap: {},
            lastTimerTriggerDate: Date()
        )

        // Time tab
        TerminalCashCardInfo(
            pair: pair,
            snapshot: nil,
            onSetTap: {},
            lastTimerTriggerDate: Date()
        )

        // Loading state
        TerminalCashCardInfo(
            pair: pair,
            snapshot: nil,
            onSetTap: {},
            isLoading: true,
            lastTimerTriggerDate: Date()
        )
    }
    .padding()
    .background(Color.colorTabBar)
}
