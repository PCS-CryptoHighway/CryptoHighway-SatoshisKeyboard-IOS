//
//  SearchAndFavoritesSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 14.10.2025.
//

import SwiftUI

struct SearchAndFavoritesSheet: View {
    @Binding var searchSelection: Int
    @Binding var searchText: String
    var body: some View {
        ZStack{
            Color.colorSurfaceDark
                .ignoresSafeArea()
            
            VStack(spacing: 0){
                //MARK: Search Component
                SearchField(searchText: $searchText)
                    .padding(.top, normalizeHeight(30))
                    .padding(.horizontal, normalizeWidth(16))
                
                
                ScrollableUnderlinePicker(selection: $searchSelection, items: ["Favorites", "New", "USD", "USDT", "BNB", "PEPE", "XRP"])
                    .padding(.top, normalizeHeight(16))
                
                ScrollView(showsIndicators: false) {
                 FavoritesCoin(isFavorite: true, coinName: "100BTC", toCoin: "/USDC", vol: "Vol 104,08M", multiplier: "5x", isTakerFreePromo: true, current: "0,00793", pnl: "-%2,10")
                    
                    FavoritesCoin(isFavorite: true, coinName: "100BTC", toCoin: "/USDC", vol: "Vol 104,08M", multiplier: "5x", isTakerFreePromo: false, current: "0,00793", pnl: "-%2,10")
                    
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(16))
                Spacer()
            }
            
        }
        .presentationDetents([.height(normalizeHeight(635))])
    }
}

