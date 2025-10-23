//
//  CryptoMarket.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct CryptoMarket: View {
    @EnvironmentObject private var router: MainFlowRouter
    @StateObject private var binanceVM = BinanceViewModel()
    @State private var selectedSymbol: String = "BTC"
    @State private var selectedTime: String = "1s"
    @State private var value: Double = 0
    @State private var coinValue: Double = 0
    @State private var selection: Int = 0
    @State private var orderSelection: Int = 0
    @State private var searchFavorite: Bool = false
    @State private var searchText: String = ""
    @State private var searchSelection: Int = 0
    @State private var showIntervals: Bool = false
    @State private var selectedIntervals: Set<String> = ["1s","1m","3m","5m","30m", "1h"]
    
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                ScrollViewReader { proxy in
                    VStack(spacing: 0){
                        Header(pageName: "CryptoMarket"){
                            router.pushProfile(from: .crypto)
                        }
                        
                        ScoreHeading()
                            .onTapGesture {
                                withAnimation {
                                    proxy.scrollTo("top", anchor: .top)
                                }
                            }
                        
                        TimeButtons(intervals: $selectedIntervals, selectedTime: $selectedTime, moreAction: {
                            showIntervals = true
                        }, onAnyTap: {
                            withAnimation {
                                proxy.scrollTo("top", anchor: .top)
                            }
                        })
                        .padding(.leading, normalizeWidth(16))
                        .padding(.trailing, normalizeWidth(100))
                        .padding(.top, normalizeHeight(30))
                        
                        FavoritesCoinsAndSearch(selectedSymbol: $selectedSymbol, action: {
                            searchFavorite = true
                        }, onAnyTap: {
                            withAnimation {
                                proxy.scrollTo("top", anchor: .top)
                            }
                        })
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(7))
                        
                        ScrollView(showsIndicators: false){
                            LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]){
                                Color.clear
                                    .frame(height: 1)
                                    .id("top")
                                
                                PriceLineChart(symbol: "\(selectedSymbol)USDT", interval: selectedTime, backfillLimit: 100)
                                    .padding(.horizontal, normalizeWidth(16))
                                    .padding(.top, normalizeHeight(7))
                                    .environmentObject(binanceVM)
                                
                                
                                CoinAction(
                                    text: selectedSymbol,
                                    pnl: formattedPnl(pct: binanceVM.dayChangePct),
                                    current: formattedPrice(binanceVM.lastPrice)
                                )
                                .padding(.top, normalizeHeight(16))
                                .padding(.horizontal, normalizeWidth(16))
                                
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
                                .padding(.horizontal, normalizeWidth(26))
                                
                                ActionButton(
                                    shortAction: {
                                        //Short Action
                                    },
                                    action: {
                                        //Action
                                    },
                                    longAction: {
                                        //Long Action
                                    }
                                )
                                .padding(.top, normalizeWidth(12))
                                
                                
                                Section {
                                    PositionsCard()
                                    PositionsCard()
                                    PositionsCard()
                                    Spacer()
                                } header: {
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
                                    .background(Color.colorBackgroundDark)
                                }
                            }
                        }
                        
                        Spacer()
                    }
                }
            }
            .sheet(isPresented: $searchFavorite) {
                SearchAndFavoritesSheet(searchSelection: $searchSelection, searchText: $searchText)
                    .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showIntervals) {
                IntervalsSheet(selected: $selectedIntervals)
                    .presentationDragIndicator(.visible)
            }
        }
    }
    
    private func formattedPrice(_ p: Double) -> String {
        guard p > 0 else { return "--" }
        let frac: Int
        if p < 0.0001 { frac = 8 }
        else if p < 0.01 { frac = 6 }
        else if p < 1 { frac = 4 }
        else { frac = 2 }
        return p.formatted(.number.precision(.fractionLength(frac)).grouping(.never))
    }
    
    private func formattedPnl(pct: Double) -> String {
        let sign = pct >= 0 ? "+" : "-"
        return "\(sign)\(abs(pct).formatted(.number.precision(.fractionLength(2))))%"
    }
}

#Preview {
    CryptoMarket()
}
