import SwiftUI

struct CryptoTickerRow: View {
    let ticker: Ticker24h

    private var baseSymbol: String {
        ticker.symbol.hasSuffix("USDT")
            ? String(ticker.symbol.dropLast(4))
            : ticker.symbol
    }

    private var isPositive: Bool {
        !(ticker.priceChangePercent.hasPrefix("-"))
    }

    var body: some View {
        HStack {
            CoinIconView(symbol: baseSymbol, size: normalizeWidth(32))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text("\(baseSymbol)/USDT")
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(.white)
                Text(String(format: AppLocale.t("market.vol"), formatToShortNumber(ticker.quoteVolume)))
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color(hex: "787D8F"))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(ticker.lastPrice)
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.white)
                Text("\(ticker.priceChangePercent)%")
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(isPositive ? Color.green : Color.red)
            }
        }
        .padding(normalize(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color(hex: "031822"))
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}
