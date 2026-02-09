import SwiftUI

struct Trade: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @State private var selection: Int = 0
    @State private var selectedTrade: UserStoreItem?
    let items = ["Trades", "Requests", "Your Requests"]

    @State private var acceptSelectedBid: BidStoreItem?
    @State private var rejectSelectedBid: BidStoreItem?

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                Header(pageName: "Trade") { router.pop() }

                ScoreHeading()

                Button {
                    router.pop()
                } label: {
                    HStack {
                        Image("ArrowLeft")
                            .resizable()
                            .renderingMode(.template)
                            .frame(
                                width: normalizeWidth(24),
                                height: normalizeWidth(24)
                            )
                            .foregroundStyle(.colorTextDark)
                        Spacer()
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))
                }

                UnderlineSegmentedPicker(
                    selection: $selection,
                    items: items,
                )
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(10))

                if selection == 0 {
                    contentUserStoreItems
                } else if selection == 1 {
                    contentUserStoreItemsBids
                } else {
                    contentUserStoreBids
                }

                Spacer(minLength: 0)
            }
        }
        .listenToLiveEquity(using: userVM)
        .sheet(
            item: $acceptSelectedBid,
            onDismiss: {
                acceptSelectedBid = nil
            },
            content: { item in
                AcceptOrRejectSheet {
                    acceptSelectedBid = nil
                } mainAction: {
                    storeItemsVM.acceptBid(id: item.id) {
                        acceptSelectedBid = nil
                        storeItemsVM.refreshUserStoreItemsBids()
                    }
                }

            }
        )
        .sheet(
            item: $rejectSelectedBid,
            onDismiss: {
                rejectSelectedBid = nil
            },
            content: { item in
                AcceptOrRejectSheet(
                    text: "Do you want to reject this request?"
                ) {
                    rejectSelectedBid = nil
                } mainAction: {
                    storeItemsVM.rejectBid(id: item.id) {
                        rejectSelectedBid = nil
                        storeItemsVM.refreshUserStoreBids()
                    }
                }

            }
        )
        .sheet(
            item: $selectedTrade,
            onDismiss: {
                selectedTrade = nil
            },
            content: { item in
                DeleteItemSheet(
                    title: "Delete Listing?",
                    description:
                        "This will remove your listing from the market.\n You can’t undo this action.",
                    action: {
                        storeItemsVM.deleteStoreItem(id: item.id) {
                            selectedTrade = nil
                            storeItemsVM.loadFirstPage(forceRefresh: true)
                            userVM.getUserItems(forceRefresh: true)
                        }
                    }
                )
            }
        )
        .onAppear {
            DispatchQueue.main.async {
                storeItemsVM.loadUserStoreItemsFirstPage(forceRefresh: true)
                storeItemsVM.loadUserStoreItemsBidsFirstPage(forceRefresh: true)
                storeItemsVM.loadUserStoreBidsFirstPage(forceRefresh: true)
            }
        }
        .refreshable {
            storeItemsVM.refreshUserStoreItems()
            storeItemsVM.refreshUserBids()
            storeItemsVM.refreshUserStoreItemsBids()
        }
    }

    // MARK: - User Bids Content
    @ViewBuilder
    private var contentUserStoreItems: some View {
        if storeItemsVM.isLoadingUserItemsFirstPage
            && storeItemsVM.userStoreItems.isEmpty
        {
            ProgressView().tint(.colorPrimary2)
                .padding(.top, normalizeHeight(24))

        } else if let err = storeItemsVM.userItemsError,
            storeItemsVM.userStoreItems.isEmpty
        {
            VStack(spacing: normalizeHeight(12)) {
                Text(err)
                    .font(.dmSans(normalize(14), weight: .regular))
                    .foregroundStyle(.colorError)
                    .multilineTextAlignment(.center)
                Button("Retry") {
                    storeItemsVM.loadUserStoreItemsFirstPage(forceRefresh: true)
                }
                .font(.dmSans(normalize(14), weight: .medium))
                .foregroundStyle(.colorPrimary1)
            }
            .padding(.top, normalizeHeight(24))

        } else if storeItemsVM.userStoreItems.isEmpty {
            Text("No Sales Yet!")
                .font(.dmSans(normalize(14), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
                .padding(.top, normalizeHeight(24))

        } else {
            ScrollView {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(storeItemsVM.userStoreItems) { item in
                        TradeItem(
                            tradeText:
                                "\(item.name)",
                            quantity: item.quantity,
                            closeTrade: {
                                selectedTrade = item
                            }
                        )
                        .onAppear {
                            DispatchQueue.main.async {
                                // infinite scroll trigger: son 3 elemana yaklaşınca
                                if item.id
                                    == storeItemsVM.userStoreItems.suffix(3)
                                    .first?
                                    .id
                                {
                                    storeItemsVM.loadMoreUserStoreItems()
                                }
                            }
                        }
                    }

                    if storeItemsVM.isLoadingUserItemsMore {
                        HStack {
                            ProgressView().scaleEffect(0.8)
                            Text("Loading more...")
                                .font(.dmSans(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextMutedDark)
                        }
                        .padding(.vertical, normalizeHeight(16))
                    } else if storeItemsVM.canLoadMoreUserItems {
                        Button("Retry loading more") {
                            storeItemsVM.loadMoreUserStoreItems()
                        }
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorPrimary1)
                        .padding(.vertical, normalizeHeight(12))
                    }
                }
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(12))
            }
        }
    }

    @ViewBuilder
    private var contentUserStoreItemsBids: some View {
        if storeItemsVM.isLoadingUserItemsBidsFirstPage
            && storeItemsVM.userStoreItemsBids.isEmpty
        {
            ProgressView().tint(.colorPrimary2)
                .padding(.top, normalizeHeight(24))

        } else if let err = storeItemsVM.userItemsBidsError,
            storeItemsVM.userStoreItemsBids.isEmpty
        {
            VStack(spacing: normalizeHeight(12)) {
                Text(err)
                    .font(.dmSans(normalize(14), weight: .regular))
                    .foregroundStyle(.colorError)
                    .multilineTextAlignment(.center)
                Button("Retry") {
                    storeItemsVM.loadUserStoreItemsBidsFirstPage(
                        forceRefresh: true
                    )
                }
                .font(.dmSans(normalize(14), weight: .medium))
                .foregroundStyle(.colorPrimary1)
            }
            .padding(.top, normalizeHeight(24))

        } else if storeItemsVM.userStoreItemsBids.isEmpty {
            Text("No Requests Yet!")
                .font(.dmSans(normalize(14), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
                .padding(.top, normalizeHeight(24))

        } else {
            ScrollView {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(storeItemsVM.userStoreItemsBids) { item in
                        InteractiveTradeItem(
                            isInteractive: true,
                            imageName: item.storeItemImageUrl,
                            tradeText:
                                item.storeItemName,
                            price:
                                "\(item.storeItemPrice) \(item.storeItemCurrency)",
                            requestPrice: "\(item.bid) \(item.currency)",
                            acceptAction: {
                                acceptSelectedBid = item
                            },
                            rejectAction: {
                                rejectSelectedBid = item
                            }
                        )
                        .onAppear {
                            DispatchQueue.main.async {
                                // infinite scroll trigger: son 3 elemana yaklaşınca
                                if item.id
                                    == storeItemsVM.userStoreItemsBids.suffix(3)
                                    .first?.id
                                {
                                    storeItemsVM.loadMoreUserStoreItemsBids()
                                }
                            }
                        }
                    }

                    if storeItemsVM.isLoadingUserItemsBidsMore {
                        HStack {
                            ProgressView().scaleEffect(0.8)
                            Text("Loading more...")
                                .font(.dmSans(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextMutedDark)
                        }
                        .padding(.vertical, normalizeHeight(16))
                    } else if storeItemsVM.canLoadMoreUserItemsBids {
                        Button("Retry loading more") {
                            storeItemsVM.loadMoreUserStoreItemsBids()
                        }
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorPrimary1)
                        .padding(.vertical, normalizeHeight(12))
                    }
                }
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(12))
            }
        }
    }

    @ViewBuilder
    private var contentUserStoreBids: some View {
        if storeItemsVM.isLoadingUserStoreBidsFirstPage
            && storeItemsVM.userStoreBids.isEmpty
        {
            ProgressView().tint(.colorPrimary2)
                .padding(.top, normalizeHeight(24))

        } else if let err = storeItemsVM.userStoreBidsError,
            storeItemsVM.userStoreBids.isEmpty
        {
            VStack(spacing: normalizeHeight(12)) {
                Text(err)
                    .font(.dmSans(normalize(14), weight: .regular))
                    .foregroundStyle(.colorError)
                    .multilineTextAlignment(.center)
                Button("Retry") {
                    storeItemsVM.loadUserStoreBidsFirstPage(forceRefresh: true)
                }
                .font(.dmSans(normalize(14), weight: .medium))
                .foregroundStyle(.colorPrimary1)
            }
            .padding(.top, normalizeHeight(24))

        } else if storeItemsVM.userStoreBids.isEmpty {
            Text("No Requests Yet!")
                .font(.dmSans(normalize(14), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
                .padding(.top, normalizeHeight(24))

        } else {
            ScrollView {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(storeItemsVM.userStoreBids) { item in
                        InteractiveTradeItem(
                            imageName: item.storeItemImageUrl,
                            tradeText:
                                item.storeItemName,
                            price:
                                "\(item.storeItemPrice) \(item.storeItemCurrency)",
                            requestPrice: "\(item.bid) \(item.currency)"
                        )
                        .onAppear {
                            DispatchQueue.main.async {
                                // infinite scroll trigger: son 3 elemana yaklaşınca
                                if item.id
                                    == storeItemsVM.userStoreBids.suffix(3)
                                    .first?
                                    .id
                                {
                                    storeItemsVM.loadMoreUserStoreBids()
                                }
                            }
                        }
                    }

                    if storeItemsVM.isLoadingUserStoreBidsMore {
                        HStack {
                            ProgressView().scaleEffect(0.8)
                            Text("Loading more...")
                                .font(.dmSans(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextMutedDark)
                        }
                        .padding(.vertical, normalizeHeight(16))
                    } else if storeItemsVM.canLoadMoreUserStoreBids {
                        Button("Retry loading more") {
                            storeItemsVM.loadMoreUserStoreBids()
                        }
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorPrimary1)
                        .padding(.vertical, normalizeHeight(12))
                    }
                }
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(12))
            }
        }
    }
}

#Preview {
    Trade()
        .environmentObject(UserViewModel())
        .environmentObject(StoreItemsViewModel())
}
