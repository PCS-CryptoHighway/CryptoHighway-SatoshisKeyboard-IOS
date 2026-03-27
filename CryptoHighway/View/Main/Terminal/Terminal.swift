//
//  HomeView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct Terminal: View {
    @EnvironmentObject private var router: MainFlowRouter

    @StateObject private var vm = TerminalViewModel()

    @FocusState private var searchFocused: Bool

    var pageName: String = "Terminal"

    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var caravanVM: CaravanViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var caravanTopupsVM: CaravanTopupsViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var gamesVM: GamesViewModel
    @EnvironmentObject var notificationsVM: NotificationsDevicesViewModel

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.colorTabBar
                .ignoresSafeArea()
            ZStack(alignment: .bottomTrailing) {
                mainContent()
            }
            .ignoresSafeArea(edges: .bottom)
            .onTapGesture {
                if vm.showSearch {
                    withAnimation {
                        searchFocused = false
                        vm.showSearch = false
                    }
                }
            }
            .listenToLiveEquity(using: userVM)
            .onAppear(perform: setupView)
            .onDisappear {
                vm.showSearch = false
            }
            .onChange(
                of: vm.selectedSearchIndex,
                handleSearchChange
            )
            .onChange(of: vm.selectedItem, handleItemSelection)
            .onReceive(storeItemsVM.$buyStoreError) { error in
                if error != nil, let lastSelectedItem = vm.selectedItem {
                    vm.activeSheet = .insufficientBalance(
                        item: lastSelectedItem
                    )
                }
            }
            .onReceive(storeItemsVM.$bidStoreError) { error in
                if error != nil, let lastSelectedItem = vm.selectedItem {
                    vm.activeSheet = .insufficientBalance(
                        item: lastSelectedItem
                    )
                }
            }
            .scrollDismissesKeyboard(.immediately)
            .sheet(item: $vm.activeSheet, onDismiss: { vm.selectedItem = nil })
            { sheetType in
                sheetContent(for: sheetType)
            }
            .safeAreaInset(edge: .bottom) {
                HStack {
                    Spacer()
                    FloatingPlusButton(color: .colorPrimary1) {
                        vm.activeSheet = .inventory
                    }
                    .padding(.trailing, normalizeWidth(16))
                }
                .padding(.bottom, normalizeHeight(16))
            }
        }
    }
}

#Preview {
    Terminal()
        .environmentObject(UserViewModel())
        .environmentObject(StoreItemsViewModel())
        .environmentObject(CaravanViewModel())
        .environmentObject(CaravanTopupsViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(LFAViewModel())
        .environmentObject(LFAStore())
        .environmentObject(GamesViewModel())
        .environmentObject(RealTimeViewModel())
}

extension Terminal {
    private func mainContent() -> some View {
        VStack(spacing: 0) {
            Header(pageName: "Terminal") {
                router.pushProfile(context: .terminal)
            }
            ScoreHeading()

            VStack {
                PageTitle(
                    title: "Caravan",
                    colors: [
                        .colorTextDark, Color(hex: "#9DECC2"), .colorPrimary1,
                    ]
                )
//                CaravanSection(
//                    caravanIndex: $vm.caravanIndex,
//                    goldIndex: $vm.goldIndex,
//                    usdIndex: $vm.usdIndex
//                )
//                .padding(.top, normalizeHeight(12))

                // Merchant UI
                PageTitle(title: "Merchant", colors: [.colorTextDark])
                    .padding(.top, normalizeHeight(35))

//                MerchantSearchFilter(
//                    games: gamesVM.games,
//                    selectedSearchIndex: $vm.selectedSearchIndex,
//                    sort: $vm.sort,
//                    showSearch: $vm.showSearch,
//                    searchText: $vm.searchText,
//                    isFocused: $searchFocused
//                )
//                .padding(.horizontal, normalizeWidth(16))

//                MerchantItems(
//                    games: gamesVM.games,
//                    selectedSearchIndex: $vm.selectedSearchIndex,
//                    searchText: $vm.searchText,
//                    sort: $vm.sort,
//                    selectedItem: $vm.selectedItem
//                )
//                .padding(.bottom, normalizeHeight(75))
            }
//            Spacer()
        }
    }

    private func setupView() {
        DispatchQueue.main.async {
            caravanVM.getCurrentCaravanRotation()
            caravanTopupsVM.load()
            vm.caravanIndex = 0
            storeItemsVM.gameId = vm.gameIdForCurrentIndex()
            storeItemsVM.loadFirstPage(forceRefresh: true)
            gamesVM.loadFirstPage(forceRefresh: true)
        }
    }

    private func handleSearchChange(_ old: Int, _ new: Int) {
        storeItemsVM.gameId = vm.gameIdForCurrentIndex()
        storeItemsVM.refresh()
    }

    private func handleItemSelection(_ old: StoreItem?, _ new: StoreItem?) {
        if let item = new {
            vm.activeSheet = .itemDetail(item: item)
        }
    }

    @ViewBuilder
    private func sheetContent(for sheetType: ActiveSheet) -> some View {
        switch sheetType {
        case .inventory:
            CreateStoreItem { selected in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    vm.activeSheet = .openMerchant(item: selected)
                }
            }

        case .openMerchant(let item):
            OpenMerchant(
                item: item,
                price: $vm.price,
                quantity: $vm.quantity,
                total: $vm.total,
                note: $vm.note,
                cancelAction: { vm.activeSheet = nil },
                listForSaleAction: {
                    storeItemsVM.createStoreItem(
                        userItemId: item.id,
                        price: vm.price,
                        quantity: Int(vm.quantity) ?? 1,
                        note: vm.note
                    ) {
                        vm.activeSheet = nil
                        storeItemsVM.refresh()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            vm.activeSheet = .success
                        }
                    }
                }
            )
            .presentationDragIndicator(.visible)

        case .itemDetail(let item):
            // Detay logic'i (Kendi item'ın mı başkasının mı?)
            if FirebaseAuthService.shared.currentUser?.uid == item.sellerId {
                DeleteItemSheet(
                    title: "Delete Listing?",
                    description:
                        "This will remove your listing from the market.\n You can’t undo this action.",
                    action: {
                        storeItemsVM.deleteStoreItem(id: item.id) {
                            vm.activeSheet = nil
                            storeItemsVM.loadFirstPage(forceRefresh: true)
                            userVM.getUserItems(forceRefresh: true)
                        }
                    }
                )
            } else {
                NavigationStack {
                    BuyItemModal(
                        itemId: item.itemId,
                        bidAskText: $vm.bidAskText,
                        imageUrl: item.imageUrl,
                        itemText: item.name,
                        itemPrice: item.price,
                        itemCurrency: item.currency,
                        description: item.description,
                        note: $vm.note
                    ) {
                        // Buy Action Logic buraya
                        handleBuyOrBid(for: item)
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
                bidAskText: $vm.bidAskText
            ) {
                // Insufficient Balance Logic
                handleBidFromBalanceSheet(for: item)
            }
            .presentationDragIndicator(.visible)
            .onAppear { userVM.getUserWallet() }
        }
    }

    private func handleBuyOrBid(for item: StoreItem) {
        if !vm.bidAskText.isEmpty {
            storeItemsVM.bidStoreItem(id: item.id, bid: vm.bidAskText) {
                vm.activeSheet = nil
                vm.selectedItem = nil
            }
        } else {
            storeItemsVM.buyStoreItem(id: item.id) {
                vm.activeSheet = nil
                userVM.getUserWallet(forceRefresh: true)
            }
        }
    }

    private func handleBidFromBalanceSheet(for item: StoreItem) {
        if !vm.bidAskText.isEmpty {
            storeItemsVM.bidStoreItem(id: item.id, bid: vm.bidAskText) {
                vm.activeSheet = nil
            }
        } else {
            // Add Funds logic
        }
    }
}
