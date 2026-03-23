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
            HStack(spacing: normalizeWidth(8)) {

                Button {
                    hapticFeedback()
                    isMarketMode = true
                    onMarketModeSelected?()
                } label: {
                    HStack {
                        if isMarketMode {
                            Image("checkGreen")
                                .resizable()
                                .renderingMode(.template)
                                .frame(
                                    width: normalizeWidth(16),
                                    height: normalizeWidth(16)
                                )
                                .foregroundStyle(.brand)
                        } else {
                            Circle()
                                .frame(
                                    width: normalizeWidth(16),
                                    height: normalizeWidth(16)
                                )
                                .foregroundStyle(.colorTextDark.opacity(0.1))
                        }

                        Text("Market Price")
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(.colorTextDark)
                    }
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

            Rectangle()
                .frame(height: 1)
                .padding(.horizontal, -normalizeHeight(18))
                .foregroundStyle(.colorTabBar)

            HStack {
                Button {
                    hapticFeedback()
                    isMarketMode = false
                } label: {
                    HStack {
                        if isMarketMode {
                            Circle()
                                .frame(
                                    width: normalizeWidth(16),
                                    height: normalizeWidth(16)
                                )
                                .foregroundStyle(.colorTextDark.opacity(0.1))
                        } else {
                            Image("checkGreen")
                                .resizable()
                                .renderingMode(.template)
                                .frame(
                                    width: normalizeWidth(16),
                                    height: normalizeWidth(16)
                                )
                                .foregroundStyle(.brand)
                        }

                        Text("Limit Price")
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(.colorTextDark)
                    }
                }

                Spacer()

                Button {
                    //Open Edit Limit Order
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
                .disabled(isMarketMode)

            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(10))
        .frame(maxWidth: .infinity)
        .background(backgroundView)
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
