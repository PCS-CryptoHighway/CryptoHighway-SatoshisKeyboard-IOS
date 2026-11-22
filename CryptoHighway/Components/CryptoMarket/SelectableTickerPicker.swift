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
                .font(.inter(normalize(12), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
            LivePriceText(symbol: text, font: .inter(normalize(8), weight: .bold))
        }
        .padding(.vertical, normalizeHeight(2))
        .padding(.horizontal, normalizeWidth(12))
        .background(
            Group {
                if isSelected {
                    ZStack(alignment: .center) {
                        RoundedRectangle(cornerRadius: normalize(2))
                            .foregroundStyle(Color.rdlGirdi)
                        Rectangle()
                            .frame(height: normalizeHeight(1))
                            .foregroundStyle(Color.rdlAmberCH)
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
                            hapticFeedback()   // üç duyu: göz + parmak (Market dirilişi, 2026-09-14)
                            selectedSymbol = item.symbol
                            onAnyTap()
                        }
                        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                    }
                }
                .padding(.horizontal, normalizeWidth(4))
            }
            .frame(height: normalizeHeight(32))
            // 🔴 SIMULATED İŞARETİ (2026-09-14, Apple 3.1.5(a)).
            //    Bu şerit CANLI fiyat basıyor ve Market dirilince
            //    `simulated_kapsam_guard` onu yakaladı.
            // ⚠ İŞARET SATIR BAŞINA DEĞİL ŞERİT BAŞINA: tek satır 8 punto ve
            //    oraya kelime sığmaz; sığdırılsaydı okunmaz olurdu ve
            //    "var ama görünmüyor" en kötü hâldir. Şeridin sağ ucunda,
            //    listeyle birlikte kayan tek bir mühür.
            .overlay(alignment: .trailing) {
                Text(AppLocale.t("sim.badge"))
                    .rdlYazi(.rozet)   // X390: mühür bir ROZETtir (plan § 0.3 rol kuralı 700 · 10 px; emsal `TerminalValueCard`)
                    .skSatirSarar(dogalEn: true)   // #469: mühür küçülmez, sözcük bölünmez
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.horizontal, normalizeWidth(2))
                    .background(Color.rdlZemin.opacity(0.85))
                    .accessibilityLabel(AppLocale.t("a11y.simulated"))
            }
            .onChange(of: selectedSymbol) { _, new in
                withAnimation {
                    proxy.scrollTo(new, anchor: .center)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
