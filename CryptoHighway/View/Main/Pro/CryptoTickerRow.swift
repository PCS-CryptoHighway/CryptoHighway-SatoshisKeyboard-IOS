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
                    .foregroundStyle(Color.rdlMetin)
                Text(String(format: AppLocale.t("market.vol"), formatToShortNumber(ticker.quoteVolume, dil: AppLocale.paraDili)))
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.celikSoluk)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(ticker.lastPrice)
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                Text(verbatim: SKSayi.yuzde(Double(ticker.priceChangePercent) ?? .nan, dil: AppLocale.paraDili, hane: 2))   // EN -1.23% · TR -%1,23 (KARAR 52 i)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(isPositive ? Color.green : Color.red)
            }
        }
        .padding(normalize(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.rdlDerinlik)   // opak satır paneli (E-1 kuralı)
                .stroke(Color.rdlCizgi, lineWidth: 1)
        )
    }
}
