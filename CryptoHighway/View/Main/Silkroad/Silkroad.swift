//
//  HomeView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct Silkroad: View {
    @EnvironmentObject private var router: MainFlowRouter
    @State private var selectedIndex: Int = 0
    @State private var selectedSearchIndex: Int = 0
    @State private var searchText : String = ""
    @State private var showBuyItem: Bool = false
    @State private var bidAskText: String = ""
    @State private var sort: String = ""
    
    var pageName: String = "Silkroad"
    var items: [String] = ["PCS", "USD", "Items"]
    
    @StateObject private var vm = StoreItemsViewModel()
    @StateObject private var caravanViewModel = CaravanViewModel()
    @State private var selectedItem: StoreItem? = nil
    @State private var caravanIndex: Int? = 1
    
    var body: some View {
        GeometryReader{ geo in
            ZStack(alignment: .bottomTrailing){
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                Group {
                    VStack(spacing: 0){
                        Header(pageName: pageName){
                            router.pushProfile()
                        }
                        
                        ScoreHeading()
                        
                        VStack{
                            PageTitle(title: "Caravan", colors: [.colorTextDark, Color(hex: "#9DECC2"), .colorPrimary1])
                            
                            CustomSegmentedPicker(selection: $selectedIndex, items: items)
                                .padding(.horizontal, normalizeWidth(58))
                                .padding(.top, normalizeHeight(12))
                            
                            Group {
                                if selectedIndex == 0 {
                                    HStack(spacing: normalizeWidth(25)){
                                        PCSBuyCard(pcsCount: "1 PCS", pcsPrice: "0.05$")
                                        PCSBuyCard(pcsCount: "10 PCS", pcsPrice: "0.5$")
                                        PCSBuyCard(pcsCount: "100 PCS", pcsPrice: "4.6$")
                                    }
                                } else if selectedIndex == 1 {
                                    HStack(spacing: normalizeWidth(25)){
                                        USDBuyCard(usdCount: "1 USD", ucsPrice: "1$")
                                        USDBuyCard(usdCount: "10 USD", ucsPrice: "10$")
                                        USDBuyCard(usdCount: "100 USD", ucsPrice: "100$")
                                    }
                                } else {
                                    CenteredHScroll(
                                        items: caravanViewModel.items,
                                        index: $caravanIndex,
                                        itemWidth: normalizeWidth(86),
                                        height: normalizeHeight(118),
                                        spacing: normalizeWidth(25)
                                    ) { item in
                                        ItemsBuyCard(item: item)
                                    }                                }
                            }
                            .padding(.top, normalizeHeight(12))
                            
                            PageTitle(title: "Merchant", colors: [.colorTextDark])
                                .padding(.top, normalizeHeight(35))
                            
                            MerchantSearch(searchText: $searchText, sort: $sort)
                                .padding(.horizontal, normalizeWidth(16))
                            
                            MerchantSearchFilter(selectedSearchIndex: $selectedSearchIndex)
                                .padding(.horizontal, normalizeWidth(16))
                            
                            MerchantItems(searchText: $searchText, sort: $sort , selectedItem: $selectedItem) {
                                withAnimation { showBuyItem = true }
                            }
                        }
                        .padding(.top, normalizeHeight(26))
                        
                        
                        Spacer()
                    }
                    
                    Button {
                        //
                    } label: {
                        Image("PlusIcon")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                            .foregroundStyle(.colorBackgroundDark)
                            .background(
                                Circle()
                                    .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                                    .foregroundStyle(.colorPrimary1)
                            )
                    }
                    .padding()
                }
                .allowsHitTesting(!showBuyItem)
                .blur(radius: showBuyItem ? 2 : 0)
                .animation(.spring(response: 0.35, dampingFraction: 0.9, blendDuration: 0), value: showBuyItem)
                
                if showBuyItem, let item = selectedItem {
                    BuyItemModal(
                        bidAskText: $bidAskText,
                        itemText: item.name,
                        itemPrice: item.price,
                        itemCurrency: item.currency,
                        description: item.description
                    ) {
                        // MARK: Buy Item action with `item`
                        if !bidAskText.isEmpty {
                            vm.bidStoreItem(id: item.id, bid: bidAskText){
                                showBuyItem = false
                            }
                        }else{
                            vm.buyStoreItem(id: item.id){
                                showBuyItem = false
                            }
                        }
                        
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(1)
                }
                
            }
            .onTapGesture {
                if showBuyItem {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.9, blendDuration: 0)) {
                        showBuyItem = false
                    }
                }
            }
            .onAppear {
                caravanViewModel.getCurrentCaravanRotation()
                caravanIndex = 0
            }
            
        }
    }
}

#Preview {
    Silkroad()
}
