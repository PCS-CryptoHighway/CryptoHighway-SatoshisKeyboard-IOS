//
//  HomeView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct Silkroad: View {
    @EnvironmentObject private var router: MainFlowRouter

    //MARK: Caravan Section
    @State private var caravanIndex: Int? = 0
    @State private var pcsIndex: Int? = 1
    @State private var usdIndex: Int? = 1

    //MARK: Merchant Filtre State'leri
    @State private var selectedSearchIndex: Int = 0
    @FocusState private var searchFocused: Bool
    @State private var searchText: String = ""
    @State private var showSearch: Bool = false
    @State private var sort: String = ""

    //MARK: Sheet State'leri
    @State private var activeSheet: ActiveSheet? = nil
    @State private var selectedItem: StoreItem? = nil

    //MARK: OpenMerchant Sheet için state'ler
    @State private var price: String = ""
    @State private var quantity: String = "1"
    @State private var total: String = ""
    @State private var openMerchantNote: String = ""

    //MARK: BuyItemModal için state'ler
    @State private var bidAskText: String = ""
    @State private var note: String = ""

    var pageName: String = "Silkroad"

    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var caravanVM: CaravanViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var caravanTopupsVM: CaravanTopupsViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var signalVM: SignalViewModel

    private func gameIdFor(index: Int) -> String? {
        switch index {
        case 1: return "game-1"
        case 2: return "game-2"
        case 3: return "game-3"
        default: return nil
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomTrailing) {
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                Group {
                    VStack(spacing: 0) {
                        Header(pageName: pageName) {
                            router.pushProfile(from: .gaming)
                        }
                        ScoreHeading()

                        VStack {
                            PageTitle(
                                title: "Caravan",
                                colors: [
                                    .colorTextDark, Color(hex: "#9DECC2"),
                                    .colorPrimary1,
                                ]
                            )

                            CaravanSection(
                                caravanIndex: $caravanIndex,
                                pcsIndex: $pcsIndex,
                                usdIndex: $usdIndex
                            )
                            .padding(.top, normalizeHeight(12))

                            PageTitle(
                                title: "Merchant",
                                colors: [.colorTextDark]
                            )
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
                                searchText: $searchText,
                                sort: $sort,
                                selectedItem: $selectedItem
                            )
                            .padding(
                                .bottom,
                                geo.safeAreaInsets.bottom == 0
                                    ? normalizeHeight(72) : 0
                            )
                        }
                    }
                    Spacer()
                }

                FloatingPlusButton(
                    color: .colorPrimary1,
                    action: {
                        activeSheet = .inventory
                    }
                )
                .padding()
                .padding(
                    .bottom,
                    geo.safeAreaInsets.bottom == 0 ? normalizeHeight(72) : 0
                )
            }
            .onTapGesture {
                if showSearch {
                    withAnimation {
                        searchFocused = false
                        showSearch = false
                    }
                }
            }
            .onAppear {
                DispatchQueue.main.async {
                    caravanVM.getCurrentCaravanRotation()
                    caravanTopupsVM.load()
                    caravanIndex = 0
                    storeItemsVM.gameId = gameIdFor(index: selectedSearchIndex)
                    storeItemsVM.loadFirstPage(forceRefresh: true)
                }
            }
            .onChange(
                of: selectedSearchIndex,
                { _, newValue in
                    storeItemsVM.gameId = gameIdFor(index: newValue)
                    storeItemsVM.refresh()
                }
            )
            .onChange(of: selectedItem) { _, newValue in
                if let item = newValue {
                    activeSheet = .itemDetail(item: item)
                }
            }
            .onReceive(storeItemsVM.$buyStoreError) { error in
                if error != nil, let lastSelectedItem = selectedItem {
                    activeSheet = .insufficientBalance(item: lastSelectedItem)
                }
            }
            .onReceive(storeItemsVM.$bidStoreError) { error in
                if error != nil, let lastSelectedItem = selectedItem {
                    activeSheet = .insufficientBalance(item: lastSelectedItem)
                }
            }
            .scrollDismissesKeyboard(.immediately)
            .sheet(
                item: $activeSheet,
                onDismiss: {
                    selectedItem = nil
                }
            ) { sheetType in
                switch sheetType {
                case .inventory:
                    CreateStoreItem { selected in
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            activeSheet = .openMerchant(item: selected)
                        }
                    }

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
                            storeItemsVM.createStoreItem(
                                userItemId: item.id,
                                price: price,
                                quantity: Int(quantity),
                                note: openMerchantNote
                            ) {
                                activeSheet = nil
                                storeItemsVM.refresh()
                                DispatchQueue.main.asyncAfter(
                                    deadline: .now() + 0.5
                                ) {
                                    activeSheet = .success
                                }
                            }
                        }
                    )
                    .presentationDragIndicator(.visible)

                case .itemDetail(let item):
                    if FirebaseAuthService.shared.currentUser?.uid
                        == item.sellerId
                    {
                        DeleteItemSheet(
                            title: "Delete Listing?",
                            description:
                                "This will remove your listing from the market.\n You can’t undo this action.",
                            action: {
                                storeItemsVM.deleteStoreItem(id: item.id) {
                                    activeSheet = nil
                                    storeItemsVM.loadFirstPage(
                                        forceRefresh: true
                                    )
                                    userVM.getUserItems(forceRefresh: true)
                                }
                            }
                        )
                    } else {
                        NavigationStack {
                            BuyItemModal(
                                bidAskText: $bidAskText,
                                imageUrl: item.imageUrl,
                                itemText: item.name,
                                itemPrice: item.price,
                                itemCurrency: item.currency,
                                description: item.description,
                                note: $note
                            ) {
                                if !bidAskText.isEmpty {
                                    storeItemsVM.bidStoreItem(
                                        id: item.id,
                                        bid: bidAskText
                                    ) {
                                        activeSheet = nil
                                        selectedItem = nil
                                    }
                                } else {
                                    storeItemsVM.buyStoreItem(id: item.id) {
                                        activeSheet = nil
                                        userVM.getUserWallet(forceRefresh: true)
                                    }
                                }
                            }
                            .toolbar(.hidden, for: .navigationBar)
                        }
                    }

                case .success:
                    Image_TextSheet(
                        imageName: "success-2",
                        text: "Item listed successfully!"
                    )
                    .presentationDetents([.height(normalizeHeight(212))])
                    .presentationDragIndicator(.visible)

                case .insufficientBalance(let item):
                    InsufficientBalanceSheet(
                        itemPrice: item.price,
                        yourBalance: userVM.wallet?.usdBalance ?? "Unknown",
                        bidAskText: $bidAskText
                    ) {
                        if !bidAskText.isEmpty {
                            storeItemsVM.bidStoreItem(
                                id: item.id,
                                bid: bidAskText
                            ) {
                                activeSheet = nil
                            }
                        } else {
                            //MARK: Add Funds
                        }
                    }
                    .presentationDragIndicator(.visible)
                    .onAppear {
                        DispatchQueue.main.async {
                            userVM.getUserWallet()
                        }
                    }
                }
            }
        }

    }
}

#Preview {
    Silkroad()
        .environmentObject(UserViewModel())
        .environmentObject(StoreItemsViewModel())
        .environmentObject(CaravanViewModel())
        .environmentObject(CaravanTopupsViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(LFAViewModel())
        .environmentObject(LFAStore())
}
