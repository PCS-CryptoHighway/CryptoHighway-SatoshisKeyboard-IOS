//
//  ItemView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI

struct TerminalCaravanView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var gamesVM: GamesViewModel
    @EnvironmentObject var caravanVM: CaravanViewModel
    @EnvironmentObject var caravanTopupsVM: CaravanTopupsViewModel
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel

    @State private var selectedSearchIndex: Int = 0
    @State private var searchText: String = ""
    @State private var showSearch: Bool = false
    @State private var sort: String = ""
    @State private var activeSheet: ActiveSheet? = nil
    @State private var selectedItem: StoreItem? = nil

    // Proactive auto-refresh — store listings change as other Operators
    // add/remove items. Without this the Store tab serves stale data
    // until manual pull-to-refresh.
    private let refreshTimer = Timer.publish(every: 8, on: .main, in: .common).autoconnect()

    //Form Inputs
    @State private var price: String = ""
    @State private var quantity: String = "1"
    @State private var total: String = ""
    @State private var note: String = ""
    @State private var bidAskText: String = ""

    @FocusState private var searchFocused: Bool

    var body: some View {
        ZStack (alignment: .bottomTrailing) {
            VStack(spacing: 0){

                if !showSearch {
                    CaravanSection()
                        .padding(.top, normalizeHeight(20))

                    Text("Merchant Zone")
                        .font(.inter(normalize(20), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, normalizeHeight(32))
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                MerchantSearchFilter(
                    games: gamesVM.games,
                    selectedSearchIndex: $selectedSearchIndex,
                    sort: $sort,
                    showSearch: $showSearch
                )
                .padding(.top, normalizeHeight(20))

                MerchantItems(
                    games: gamesVM.games,
                    selectedSearchIndex: $selectedSearchIndex,
                    searchText: $searchText,
                    sort: $sort,
                    selectedItem: $selectedItem
                )

            }
            .padding(.horizontal, normalizeWidth(16))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Color.colorTabBar)
            .safeAreaInset(edge: .bottom) {
                if showSearch {
                    searchBar
                }
            }
            .onAppear { setupView() }
            .onDisappear { showSearch = false }
            .onReceive(refreshTimer) { _ in
                // Skip refresh during search to avoid flicker; resume after.
                guard !showSearch else { return }
                storeItemsVM.gameId = gameIdForCurrentIndex()
                storeItemsVM.loadFirstPage(forceRefresh: true)
            }
            .onChange(of: showSearch) { _, new in
                if new {
                    searchFocused = true
                } else {
                    searchText = ""
                    searchFocused = false
                }
            }
            .onChange(of: selectedSearchIndex, handleSearchChange)
            .onChange(of: selectedItem, handleItemSelection)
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
            .onReceive(storeItemsVM.$marketBuyError) { error in
                // Market-buy hatası — inline resultMessage StoreItemMarketBuyModal'da gösterilir,
                // ayrıca insufficient balance sheet burada tetiklenebilir.
                if error != nil, let lastSelectedItem = selectedItem {
                    activeSheet = .insufficientBalance(item: lastSelectedItem)
                }
            }
            .scrollDismissesKeyboard(.immediately)
            .sheet(item: $activeSheet, onDismiss: { selectedItem = nil }) { sheetType in
                sheetContent(for: sheetType)
            }

            if !showSearch {
                FloatingPlusButton(color: .brand) {
                    activeSheet = .inventory
                }
                .padding()
            }
        }
    }

    @ViewBuilder
    private var searchBar: some View {
        HStack(spacing: normalizeWidth(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)

                TextField("Search", text: $searchText)
                    .focused($searchFocused)

                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.colorTextDark.opacity(0.4))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalizeHeight(12))
            .background {
                if #available(iOS 26.0, *) {
                    RoundedRectangle(cornerRadius: 100)
                        .glassEffect()
                } else {
                    RoundedRectangle(cornerRadius: 100)
                        .fill(Color(UIColor.secondarySystemBackground))
                }
            }

            Button {
                withAnimation(.easeInOut(duration: 0.2)) { showSearch = false }
            } label: {
                Image(systemName: "xmark")
                    .resizable()
                    .frame(width: normalizeWidth(18), height: normalizeWidth(18))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .padding(.vertical, normalizeHeight(14))
                    .padding(.horizontal, normalizeWidth(14))
                    .background {
                        if #available(iOS 26.0, *) {
                            Circle()
                                .glassEffect()
                        } else {
                            Circle()
                                .fill(Color(UIColor.secondarySystemBackground))
                        }
                    }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(10))
        .background(.clear)
    }

    private func setupView() {
        DispatchQueue.main.async {
            caravanVM.getCurrentCaravanRotation()
            caravanTopupsVM.load()
            storeItemsVM.gameId = gameIdForCurrentIndex()
            storeItemsVM.loadFirstPage(forceRefresh: true)
            gamesVM.loadFirstPage(forceRefresh: true)
        }
    }

    func gameIdForCurrentIndex() -> String? {
        switch selectedSearchIndex {
        case 1: return "game-1"
        case 2: return "game-2"
        case 3: return "game-3"
        default: return nil
        }
    }

    private func handleSearchChange(_ old: Int, _ new: Int) {
        storeItemsVM.gameId = gameIdForCurrentIndex()
        storeItemsVM.refresh()
    }

    private func handleItemSelection(_ old: StoreItem?, _ new: StoreItem?) {
        if let item = new {
            activeSheet = .itemDetail(item: item)
        }
    }

    @ViewBuilder
    private func sheetContent(for sheetType: ActiveSheet) -> some View {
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
                cancelAction: { activeSheet = nil },
                listForSaleAction: {
                    storeItemsVM.createStoreItem(
                        userItemId: item.id,
                        price: price,
                        quantity: Int(quantity) ?? 1,
                        note: note
                    ) {
                        activeSheet = nil
                        storeItemsVM.refresh()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            activeSheet = .success
                        }
                    }
                }
            )
            .presentationDragIndicator(.visible)

        case .itemDetail(let item):
            if FirebaseAuthService.shared.currentUser?.uid == item.sellerId {
                DeleteItemSheet(
                    title: "Delete Listing?",
                    description:
                        "This will remove your listing from the market.\n You can't undo this action.",
                    action: {
                        storeItemsVM.deleteStoreItem(id: item.id) {
                            activeSheet = nil
                            storeItemsVM.loadFirstPage(forceRefresh: true)
                            userVM.getUserItems(forceRefresh: true)
                        }
                    }
                )
            } else {
                // Per-order tap UX (plan §28 dönüşümü):
                // Direct buy + bid yerine info-only + market-buy quantity input.
                // Buy aksiyonu cascading fill'e yönlenir (referenceStoreItemId ile).
                StoreItemMarketBuyModal(item: item) {
                    activeSheet = nil
                    selectedItem = nil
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
            InsufficientBalanceSheet(
                itemPrice: item.price,
                yourBalance: userVM.wallet?.usdBalance ?? "Unknown",
                bidAskText: $bidAskText
            ) {
                handleBidFromBalanceSheet(for: item)
            }
            .presentationDragIndicator(.visible)
            .onAppear { userVM.getUserWallet() }
        }
    }

    private func handleBuyOrBid(for item: StoreItem) {
        if !bidAskText.isEmpty {
            storeItemsVM.bidStoreItem(id: item.id, bid: bidAskText) {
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

    private func handleBidFromBalanceSheet(for item: StoreItem) {
        if !bidAskText.isEmpty {
            storeItemsVM.bidStoreItem(id: item.id, bid: bidAskText) {
                activeSheet = nil
            }
        } else {
            // Add Funds logic
        }
    }
}

#Preview {
    TerminalCaravanView()
        .environmentObject(MainFlowRouter())
        .environmentObject(CaravanViewModel())
        .environmentObject(CaravanTopupsViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(GamesViewModel())
        .environmentObject(UserViewModel())
}
