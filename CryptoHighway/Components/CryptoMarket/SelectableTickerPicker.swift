//
//  SelectableTickerPicker.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.09.2025.
//

import SwiftUI

struct TickerItem: Identifiable, Hashable {
    let symbol: String
    let price: String
    var id: String { symbol }
}

struct SelectableTicker: View {
    let text: String
    let price: String
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 0) {
            Text(text)
                .font(.dmSans(normalize(12), weight: .bold))
                .foregroundStyle(.colorTextDark)
            Text(price)
                .font(.dmSans(normalize(8), weight: .bold))
                .foregroundStyle(.colorTextDark)
        }
        .padding(.vertical, normalizeHeight(2))
        .padding(.horizontal, normalizeWidth(13))
        .background(
            Group {
                if isSelected {
                    ZStack(alignment: .center) {
                        RoundedRectangle(cornerRadius: normalize(2))
                            .foregroundStyle(.colorSurfaceDark3)
                        Rectangle()
                            .frame(height: normalizeHeight(1))
                            .foregroundStyle(.colorPrimary2)
                            .offset(y: normalizeHeight(2))
                    }
                }
            }
        )
    }
}

struct SelectableTickerPicker: View {
    let items: [TickerItem]
    @Binding var selectedSymbol: String
    var onAnyTap: () -> Void = { }
    var spacing: CGFloat = normalizeWidth(8)

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(items) { item in
                SelectableTicker(
                    text: item.symbol,
                    price: item.price,
                    isSelected: selectedSymbol == item.symbol
                )
                .onTapGesture {
                    selectedSymbol = item.symbol
                    onAnyTap()
                }
            }
        }
    }
}
