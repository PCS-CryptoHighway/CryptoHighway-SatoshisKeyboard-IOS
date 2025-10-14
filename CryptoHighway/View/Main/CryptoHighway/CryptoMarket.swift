//
//  CryptoMarket.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct CryptoMarket: View {
    //    @StateObject private var vm = CryptoMarketViewModel()
    @EnvironmentObject private var router: MainFlowRouter
    @State private var selectedSymbol: String = "PEPE"
    @State private var value: Double = 0
    @State private var coinValue: Double = 0
    @State private var selection: Int = 0
    @State private var orderSelection: Int = 0
    @State private var searchFavorite: Bool = false
    @State private var searchText: String = ""
    @State private var searchSelection: Int = 0
    
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack(spacing: 0){
                    Header(pageName: "CryptoMarket"){
                        router.pushProfile(from: .crypto)
                    }
                    
                    ScoreHeading()
                    
                    TimeButtons()
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(30))
                    
                    FavoritesCoinsAndSearch(selectedSymbol: $selectedSymbol){
                        searchFavorite = true
                    }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(7))
                    
                    CoinAction()
                        .padding(.top, normalizeHeight(16))
                    
                    HStack {
                        Text("1x")
                            .font(.dmSans(normalize(14), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark2)
                        
                        LinearDotsSlider(value: $value, tickCount: 5, trackHeight: 2, thumbSize: 8,dotSize: 6, valueLabel: { v in "\(Int(v))x" })
                            .padding(.horizontal)
                        
                        
                        Text("1000x")
                            .font(.dmSans(normalize(14), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark2)
                    }
                    .padding(.horizontal)
                    .padding(.top, normalizeHeight(13))
                    
                    HStack (alignment: .top){
                        VStack {
                            CoinCurrentValue()
                            
                            LimitMarketPicker(items: ["Limit", "Market"], selection: $selection)
                        }
                        
                        Spacer()
                        
                        VStack{
                            CoinCurrentValue(currentValue: "\(Int(coinValue)) USD")
                            
                            LinearDotsSlider(
                                value: $coinValue,
                                mode: .coin(min: 0, max: 500),
                                tickCount: 5, trackHeight: 1,
                                thumbSize: 6, dotSize: 4
                            )
                            .frame(width: normalizeWidth(140))
                        }
                    }
                    .padding(.top, normalizeHeight(17))
                    .padding(.horizontal, normalizeWidth(16))
                    
                    ActionButton {
                        //MARK: Action Button
                    }
                    .padding(.top, normalizeWidth(12))
                    
                    HStack{
                        UnderlineSegmentedPicker(selection: $orderSelection, items: ["Positions", "Orders", "Trades"])
                        
                        CloseBearBullButton(action: {
                            //MARK: Close Bear
                        }, text: "Close\n Bear")
                        
                        CloseBearBullButton(action: {
                            //MARK: Close Bull
                        }, text: "Close\n Bull")
                        
                        CloseBearBullButton(action: {
                            //MARK: Close All
                        }, text: "Close\n All")
                        
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeWidth(16))
                    
                    ScrollView(showsIndicators: false) {
                        PositionsCard()
                        PositionsCard()
                        PositionsCard()
                    }
                    
                    
                    Spacer()
                }
            }
            .sheet(isPresented: $searchFavorite) {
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
                .presentationDragIndicator(.visible)
            }
        }
    }
}

#Preview {
    CryptoMarket()
}
