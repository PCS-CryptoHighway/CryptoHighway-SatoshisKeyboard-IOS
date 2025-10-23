//
//  FavoritesCoinsAndSearch.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.09.2025.
//

import SwiftUI

struct FavoritesCoinsAndSearch: View {
    @Binding var selectedSymbol: String
    var action: () -> Void = {}
    var onAnyTap: () -> Void = {}
    
    let items:[TickerItem]=[
        TickerItem(symbol: "BTC", price: "$0.0004"),
        TickerItem(symbol: "XRP", price: "$3.52"),
        TickerItem(symbol: "BNB", price: "$118.000"),
        TickerItem(symbol: "DOGE", price: "$0.2703"),
        TickerItem(symbol: "SOL", price: "$190")
    ]
    
    var body: some View {
        HStack{
            Button {
                //MARK: Favorite Action
                action()
            } label: {
                Image("star")
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(.colorTextMutedDark)
                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
            }
            
            
            SelectableTickerPicker(items: items, selectedSymbol: $selectedSymbol,onAnyTap: {
                onAnyTap()
            })
            
            Button {
                //MARK: Search Action
                action()
            } label: {
                Image("MagnifyingGlass")
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(.colorTextDark)
                    .frame(width: normalizeWidth(20), height: normalizeWidth(20))
            }
        }
    }
}
