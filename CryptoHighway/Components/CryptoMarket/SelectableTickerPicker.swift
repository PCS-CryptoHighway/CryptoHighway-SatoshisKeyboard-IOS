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
            LivePriceText(symbol: text, font: .dmSans(normalize(8), weight: .bold))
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
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: spacing) {
                    ForEach(items) { item in
                        SelectableTicker(
                            text: item.symbol,
                            price: item.price,
                            isSelected: selectedSymbol == item.symbol
                        )
                        .id(item.id)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedSymbol = item.symbol
                            onAnyTap()
                        }
                        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                    }
                }
                .padding(.horizontal, normalizeWidth(4))
            }
            .frame(height: normalizeHeight(32))
            .onChange(of: selectedSymbol) { _, new in
                withAnimation {
                    proxy.scrollTo(new, anchor: .center)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
