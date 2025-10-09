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
    @State private var showSearch: Bool = false
    @State private var bidAskText: String = ""
    @State private var sort: String = ""
    @State private var note: String = ""
    
    var pageName: String = "Silkroad"
    var items: [String] = ["PCS", "USD", "Items"]
    
    @StateObject private var vm = StoreItemsViewModel()
    @StateObject private var caravanViewModel = CaravanViewModel()
    @StateObject private var userViewModel = UserViewModel()
    @State private var selectedItem: StoreItem? = nil
    @State private var caravanIndex: Int? = 1
    @State private var showInventory: Bool = false
    @State private var openMerchantItem: UserItem?
    @State private var price: String = ""
    @State private var quantity: String = "1"
    @State private var total: String = ""
    @State private var openMerchantNote: String = ""
    @State private var showSuccessSheet: Bool = false
    
    var body: some View {
        GeometryReader{ geo in
            ZStack(alignment: .bottomTrailing){
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                Group {
                    VStack(spacing: 0){
                        Header(pageName: pageName){
                            router.pushProfile(from: .gaming)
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
                                    }
                                }
                            }
                            .padding(.top, normalizeHeight(12))
                            
                            PageTitle(title: "Merchant", colors: [.colorTextDark])
                                .padding(.top, normalizeHeight(35))
                            
                            MerchantSearchFilter(
                                selectedSearchIndex: $selectedSearchIndex,
                                sort: $sort,
                                showSearch: $showSearch,
                                searchText: $searchText
                            )
                                .padding(.horizontal, normalizeWidth(16))
                            
                            MerchantItems(
                                vm: vm,
                                searchText: $searchText,
                                sort: $sort,
                                selectedItem: $selectedItem
                            )
                        }
                    }
                    
                    
                    Spacer()
                }
                
                FloatingPlusButton(color: .colorPrimary1, action: {
                    showInventory = true
                })
                .padding()
            }
        }
        .onTapGesture {
            withAnimation {
                showSearch = false
            }
        }
        .onAppear {
            caravanViewModel.getCurrentCaravanRotation()
            caravanIndex = 0
        }
        .sheet(isPresented: $showInventory) {
            CreateStoreItem(vm: userViewModel) {selected in
                openMerchantItem = selected
                showInventory = false
            }
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $openMerchantItem) { item in
            OpenMerchant(
                item: item,
                price: $price,
                quantity: $quantity,
                total: $total,
                note: $openMerchantNote,
                cancelAction: {
                    //Close OpenMerchantSheet
                    openMerchantItem = nil
                },
                listForSaleAction: {
                    vm.createStoreItem(userItemId: item.id, price: price, quantity: Int(quantity), note: openMerchantNote) {
                        openMerchantItem = nil
                        vm.refreshItems(searchText: searchText, sort: sort)
                        showSuccessSheet = true
                    }
                }
            )
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $selectedItem) { item in
            if FirebaseAuthService.shared.currentUser?.uid == item.sellerId {
                DeleteItemSheet {
                    vm.deleteStoreItem(id: item.id) {
                        selectedItem = nil
                        vm.getStoreItems()
                    }
                }
                .presentationDragIndicator(.visible)
            }else{
                BuyItemModal(bidAskText: $bidAskText, itemText: item.name, itemPrice: item.price, itemCurrency: item.currency, description: item.description, note: $note) {
                    if !bidAskText.isEmpty {
                        vm.bidStoreItem(id: item.id, bid: bidAskText){
//                            showBuyItem = false
                            selectedItem = nil
                        }
                    }else{
                        vm.buyStoreItem(id: item.id){
                            selectedItem = nil
                            vm.getStoreItems()
                        }
                    }
                    
                }
                .presentationDragIndicator(.visible)
            }
        }
        .sheet(isPresented: $showSuccessSheet) {
            Image_TextSheet(
                imageName: "success-2",
                text: "Item listed successfully!"
            )
            .presentationDetents([.height(normalizeHeight(212))])
            .presentationDragIndicator(.visible)
        }
    }
}


#Preview {
    Silkroad()
}
