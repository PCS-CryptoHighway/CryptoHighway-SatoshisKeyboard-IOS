import SwiftUI

struct TerminalCashCardInfo: View {
    var pair: PairData?
    var snapshot: PairSnapshotData?
    var isBuyMode: Bool
    var isTimeTab: Bool = false
    var overridePriceText: String? = nil
    var onTap: (() -> Void)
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
        HStack(spacing: normalizeWidth(8)) {

            //            if !isLoading {
            TimerProgressView(
                triggerDate: lastTimerTriggerDate,
                duration: 5.0,
                color: .white,
                lineWidth: 2
            )
            .frame(width: normalizeWidth(16), height: normalizeWidth(16))
            //            }

            // Yazıları yan yana, boşluksuz diziyoruz (spacing: 0)
            HStack(spacing: 0) {
                if isLoading {
                    // Loading sırasında tek parça blok görünümü (Daha düzgün shimmer için)
                    Text("Loading price information...")
                        .font(.inter(12, weight: .regular))
                        .foregroundStyle(.white.opacity(0.3))  // Shimmer için parlak zemin
                } else {
                    if isTimeTab {
                        // --- TIME TAB FORMATI ---
                        // Parça 1: "Trigger when "
                        Text("Trigger when ")
                            .font(.inter(12, weight: .regular))
                            .foregroundStyle(Color(hex: "FFFFFF").opacity(0.6))

                        // Parça 2: "1 BTC"
                        Text("1 \(baseName)")
                            .font(.inter(12, weight: .medium))
                            .foregroundStyle(Color(hex: "#00FFE6"))

                        // Parça 3: " = "
                        Text(" = ")
                            .font(.inter(12, weight: .regular))
                            .foregroundStyle(Color(hex: "FFFFFF").opacity(0.6))

                        // Parça 4: "96,000 USD"
                        Text("\(formattedPrice(lastPriceText)) \(quoteAsset)")
                            .font(.inter(12, weight: .medium))
                            .foregroundStyle(Color(hex: "#00FFE6"))

                    } else {
                        // --- NORMAL TAB FORMATI ---
                        // "1 BTC = 96,000 USD" (Tek renk, tek font)
                        Text(
                            "1 \(baseName) = \(formattedPrice(lastPriceText)) \(quoteAsset)"
                        )
                        .font(.inter(12, weight: .regular))
                        .foregroundStyle(Color(hex: "FFFFFF").opacity(0.6))
                        
                        Spacer()
                        
                        HStack{
                            Image("flame")
                                .resizable()
                                .frame(width: normalizeWidth(12), height: normalizeWidth(12))
                            Text("Gasless")
                                .font(.inter(normalize(12), weight: .semibold))
                                .foregroundStyle(Color(hex: "7CCF00"))
                        }
                        .padding(.vertical, normalizeHeight(4))
                        .padding(.horizontal, normalizeWidth(8))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(Color(hex: "7CCF00").opacity(0.2))
                        )
                        
                        Image("CaretRight")
                            .resizable()
                            .frame(width: normalizeWidth(12), height: normalizeWidth(12))
                            .foregroundStyle(.colorTextDark.opacity(0.4))
                            .padding(.leading, normalizeWidth(8))
                    }
                }
            }
            // Shimmer ve Redacted ayarları tüm gruba uygulanır
            .redacted(reason: isLoading ? .placeholder : [])
            .shimmering(active: isLoading)

            Spacer()
        }
        .padding(.leading, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(12))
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
        Button(action: onTap) {
            content
        }
        .buttonStyle(.plain)
    }
}
