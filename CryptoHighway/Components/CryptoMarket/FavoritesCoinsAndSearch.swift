//
//  FavoritesCoinsAndSearch.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.09.2025.
//

import SwiftUI

struct FavoritesCoinsAndSearch: View {
    @EnvironmentObject var favoritesVM: FavoritesViewModel
    @Binding var selectedSymbol: String
    var action: () -> Void = {}
    var onAnyTap: () -> Void = {}

    private func toBackend(_ s: String) -> String {
        let up = s.buyukHarf(.kod)
        return up.hasSuffix("USDT") ? up : up + "USDT"
    }
    
    private func toShort(_ s: String) -> String {
        let up = s.buyukHarf(.kod)
        return up.hasSuffix("USDT") ? String(up.dropLast(4)) : up
    }

    var body: some View {
        
        let backendSymbols = favoritesVM.favorites.map(\.coin).map {
            toBackend($0)
        }
        
        let items: [TickerItem] = backendSymbols.map { b in
            TickerItem(symbol: toShort(b), price: "")
        }

        HStack {
            Button {
                hapticFeedback()   // üç duyu: göz + parmak (Market dirilişi, 2026-09-14)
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
                        ? Color.rdlAmberCH : Color.rdlSolukAcik
                )
                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
            }
            .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

            SelectableTickerPicker(
                items: items,
                selectedSymbol: $selectedSymbol,
                onAnyTap: {
                    onAnyTap()
                }
            )

            Spacer()

            Button {
                hapticFeedback()   // üç duyu: göz + parmak (Market dirilişi, 2026-09-14)
                //MARK: Search Action
                action()
            } label: {
                Image("MagnifyingGlass")
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(Color.rdlMetin)
                    .frame(
                        width: normalizeWidth(20),
                        height: normalizeWidth(20)
                    )
            }
            .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
        }
    }
}
