//
//  HomeView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct Silkroad: View {
    @EnvironmentObject private var router: MainFlowRouter
    
    // State'leri gruplayarak okunabilirliği artırdık
    @State private var selectedIndex: Int = 0
    @State private var caravanIndex: Int? = 0 // Başlangıç değeri 0 daha mantıklı
    
    // Merchant Filtre State'leri
    @State private var selectedSearchIndex: Int = 0
    @FocusState private var searchFocused: Bool
    @State private var searchText : String = ""
    @State private var showSearch: Bool = false
    @State private var sort: String = ""
    
    // Sheet State'leri
    @State private var activeSheet: ActiveSheet? = nil
    @State private var selectedItem: StoreItem? = nil // onChange için hala gerekli
    
    // OpenMerchant Sheet için state'ler
    @State private var price: String = ""
    @State private var quantity: String = "1"
    @State private var total: String = ""
    @State private var openMerchantNote: String = ""
    
    // BuyItemModal için state'ler
    @State private var bidAskText: String = ""
    @State private var note: String = ""
    
    var pageName: String = "Silkroad"
    var items: [String] = ["PCS", "USD", "Items"]
    
    @StateObject private var vm = StoreItemsViewModel()
    @StateObject private var caravanViewModel = CaravanViewModel()
    @StateObject private var userViewModel = UserViewModel()
    
    private func gameIdFor(index: Int) -> String? {
        switch index {
        case 1: return "game-1"
        case 2: return "game-2"
        case 3: return "game-3"
        default: return nil
        }
    }
    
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
                            .environmentObject(userViewModel)
                        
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
                                searchText: $searchText,
                                isFocused: $searchFocused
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
                    activeSheet = .inventory
                })
                .padding()
            }
        }
        .onTapGesture {
            if showSearch{
                withAnimation {
                    searchFocused = false
                    showSearch = false
                }
            }
        }
        .onAppear {
            caravanViewModel.getCurrentCaravanRotation()
            caravanIndex = 0
            vm.gameId = gameIdFor(index: selectedSearchIndex)
            vm.loadFirstPage(forceRefresh: true)
        }
        .onChange(of: selectedSearchIndex, { _, newValue in
            vm.gameId = gameIdFor(index: newValue)
            vm.refresh()
        })
        .onChange(of: selectedItem) { _, newValue in
            if let item = newValue {
                activeSheet = .itemDetail(item: item)
            }
        }
        .onReceive(vm.$buyStoreError) { error in
            if error != nil, let lastSelectedItem = selectedItem {
                activeSheet = .insufficientBalance(item: lastSelectedItem)
            }
        }
        .scrollDismissesKeyboard(.immediately)
        .sheet(item: $activeSheet, onDismiss: {
            selectedItem = nil
        }) { sheetType in
            switch sheetType {
            case .inventory:
                CreateStoreItem(vm: userViewModel){selected in
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5){
                        activeSheet = .openMerchant(item: selected)
                    }
                }
                .presentationDragIndicator(.visible)
                
            case .openMerchant(let item):
                OpenMerchant(
                    item: item,
                    price: $price,
                    quantity: $quantity,
                    total: $total,
                    note: $note,
                    cancelAction: {
                        activeSheet = nil
                    },
                    listForSaleAction: {
                        vm.createStoreItem(userItemId: item.id, price: price, quantity: Int(quantity), note: openMerchantNote) {
                            activeSheet = nil
                            vm.refresh()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                activeSheet = .success
                            }
                        }
                    })
                .presentationDragIndicator(.visible)
                
            case .itemDetail(let item):
                if FirebaseAuthService.shared.currentUser?.uid == item.sellerId {
                    DeleteItemSheet(
                        title: "Delete Listing?",
                        description: "This will remove your listing from the market.\n You can’t undo this action."
                    ) {
                        vm.deleteStoreItem(id: item.id) {
                            activeSheet = nil
                            vm.loadFirstPage(forceRefresh: true)
                        }
                    }
                    .presentationDragIndicator(.visible)
                }else{
                    BuyItemModal(bidAskText: $bidAskText, itemText: item.name, itemPrice: item.price, itemCurrency: item.currency, description: item.description, note: $note) {
                        if !bidAskText.isEmpty {
                            vm.bidStoreItem(id: item.id, bid: bidAskText) {
                                activeSheet = nil
                                selectedItem = nil
                            }
                        }else{
                            vm.buyStoreItem(id: item.id) {
                                activeSheet = nil
                            }
                        }
                    }
                    .presentationDragIndicator(.visible)
                }
                
            case .success:
                Image_TextSheet(
                    imageName: "success-2",
                    text: "Item listed successfully!"
                )
                .presentationDetents([.height(normalizeHeight(212))])
                .presentationDragIndicator(.visible)
                
            case .insufficientBalance(let item):
                InsufficientBalanceSheet(itemPrice: item.price, yourBalance: userViewModel.wallet?.usdBalance ?? "Unknown", bidAskText: $bidAskText) {
                    if !bidAskText.isEmpty{
                        vm.bidStoreItem(id: item.id, bid: bidAskText) {
                            activeSheet = nil
                        }
                    }else{
                        //MARK: Add Funds
                    }
                }
                .presentationDragIndicator(.visible)
                .onAppear {
                    userViewModel.getUserWallet()
                }
            }
        }
        
        
    }
}


#Preview {
    Silkroad()
}
