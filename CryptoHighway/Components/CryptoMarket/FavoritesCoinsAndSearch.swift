//
//  FavoritesCoinsAndSearch.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.09.2025.
//

import SwiftUI

struct FavoritesCoinsAndSearch: View {
    @EnvironmentObject var favoritesVM: FavoritesViewModel
    @StateObject private var pricesVM = PricesViewModel()
    @Binding var selectedSymbol: String
    var action: () -> Void = {}
    var onAnyTap: () -> Void = {}

    private func toBackend(_ s: String) -> String {
        let up = s.uppercased()
        return up.hasSuffix("USDT") ? up : up + "USDT"
    }
    
    private func toShort(_ s: String) -> String {
        let up = s.uppercased()
        return up.hasSuffix("USDT") ? String(up.dropLast(4)) : up
    }
    
    private func priceText(backendSymbol: String) -> String {
        if let p = pricesVM.price(of: backendSymbol) {
            return "$\(formattedPrice(p))"
        }
        return "—"
    }

    var body: some View {
        let backendSymbols = favoritesVM.favorites.map(\.coin).map {
            toBackend($0)
        }
        
        let items: [TickerItem] = backendSymbols.map { b in
            TickerItem(symbol: toShort(b), price: priceText(backendSymbol: b))
        }

        HStack {
            Button {
                //MARK: Favorite Action
                favoritesVM.toggleFavorite(coin: "\(selectedSymbol)")
            } label: {
                Image(
                    favoritesVM.isFavorite("\(selectedSymbol)")
                        ? "starfill" : "star"
                )
                .resizable()
                .renderingMode(.template)
                .foregroundStyle(
                    favoritesVM.isFavorite("\(selectedSymbol)")
                        ? .colorPrimary2 : .colorTextMutedDark
                )
                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
            }

            SelectableTickerPicker(
                items: items,
                selectedSymbol: $selectedSymbol,
                onAnyTap: {
                    onAnyTap()
                }
            )

            Spacer()

            Button {
                //MARK: Search Action
                action()
            } label: {
                Image("MagnifyingGlass")
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(.colorTextDark)
                    .frame(
                        width: normalizeWidth(20),
                        height: normalizeWidth(20)
                    )
            }
        }
        .onChange(of: favoritesVM.favorites.map(\.coin)) { _, coins in
            let set = Set(coins.map { toBackend($0) })
            pricesVM.stop()
            if !set.isEmpty { pricesVM.startTracking(symbols: set) }
        }
        .onAppear {
            let set = Set(backendSymbols)
            if !set.isEmpty { pricesVM.startTracking(symbols: set) }
        }
        .onDisappear { pricesVM.stop() }
    }
}
