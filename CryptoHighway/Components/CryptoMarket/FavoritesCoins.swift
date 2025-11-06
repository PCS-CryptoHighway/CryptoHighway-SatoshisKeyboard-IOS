// FavoritesRow.swift
import SwiftUI

struct FavoritesRow: View {
    let isFavorite: Bool
    let shortSymbol: String  // "BTC"
    let pairSuffix: String  // "/USDT" gibi
    let currentText: String  // "$68,123.45" gibi
    let pnlText: String?  // opsiyonel (yoksa gösterme)
    var onToggleFavorite: () -> Void

    var body: some View {
        HStack(alignment: .center) {
            Image(isFavorite ? "starfill" : "star")
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                .foregroundStyle(
                    isFavorite ? .colorPrimary2 : .colorTextMutedDark
                )
                .onTapGesture { onToggleFavorite() }

            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                (Text(shortSymbol)
                    .font(.dmSans(normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                    + Text(pairSuffix)
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark))
            }
            .padding(.leading, normalizeWidth(8))

            Spacer()

            VStack(alignment: .trailing, spacing: normalizeHeight(2)) {
                Text(currentText)
                    .font(.dmSans(normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark)

                if let pnl = pnlText, !pnl.isEmpty {
                    Text(pnl)
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(
                            pnl.hasPrefix("-") ? .colorError : .colorPrimary1
                        )
                }
            }
        }
    }
}
