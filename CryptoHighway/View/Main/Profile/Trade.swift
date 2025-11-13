import SwiftUI

struct Trade: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @State private var selection: Int = 0
    let items = ["CaretDownFill", "cryptohighway"]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorBackgroundDark.ignoresSafeArea()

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

                    UnderlineSegmentedImagePicker(
                        selection: $selection,
                        items: items,
                        color: selection == 0 ? .colorPrimary1 : .colorPrimary2,
                        width: 64
                    )
                    .padding(.top, normalizeHeight(10))

                    if selection == 0 {
                        contentUserBids
                    } else {
                        Text("CryptoHighway Trades")
                            .font(.dmSans(normalize(14), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                            .padding(.top, normalizeHeight(24))
                    }

                    Spacer(minLength: 0)
                }
            }
            .task {
                storeItemsVM.loadUserBidsFirstPage()
            }
            .refreshable {
                storeItemsVM.refreshUserBids()
            }
        }
    }

    // MARK: - User Bids Content
    @ViewBuilder
    private var contentUserBids: some View {
        if storeItemsVM.isLoadingBidsFirstPage && storeItemsVM.userBids.isEmpty
        {
            ProgressView().tint(.colorPrimary2)
                .padding(.top, normalizeHeight(24))

        } else if let err = storeItemsVM.bidsError,
            storeItemsVM.userBids.isEmpty
        {
            VStack(spacing: normalizeHeight(12)) {
                Text(err)
                    .font(.dmSans(normalize(14), weight: .regular))
                    .foregroundStyle(.colorError)
                    .multilineTextAlignment(.center)
                Button("Retry") {
                    storeItemsVM.loadUserBidsFirstPage(forceRefresh: true)
                }
                .font(.dmSans(normalize(14), weight: .medium))
                .foregroundStyle(.colorPrimary1)
            }
            .padding(.top, normalizeHeight(24))

        } else if storeItemsVM.userBids.isEmpty {
            Text("No Trade Yet!")
                .font(.dmSans(normalize(14), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
                .padding(.top, normalizeHeight(24))

        } else {
            ScrollView {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(storeItemsVM.userBids) { bid in
                        TradeItem(
                            tradeText:
                                "\(bid.bid)\(bid.currency)/\(bid.storeItemPrice)\(bid.storeItemCurrency)"
                        )
                        .onAppear {
                            // infinite scroll trigger: son 3 elemana yaklaşınca
                            if bid.id
                                == storeItemsVM.userBids.suffix(3).first?.id
                            {
                                storeItemsVM.loadMoreUserBids()
                            }
                        }
                    }

                    if storeItemsVM.isLoadingBidsMore {
                        HStack {
                            ProgressView().scaleEffect(0.8)
                            Text("Loading more...")
                                .font(.dmSans(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextMutedDark)
                        }
                        .padding(.vertical, normalizeHeight(16))
                    } else if storeItemsVM.bidsError != nil
                        && storeItemsVM.canLoadMoreBids
                    {
                        Button("Retry loading more") {
                            storeItemsVM.loadMoreUserBids()
                        }
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorPrimary1)
                        .padding(.vertical, normalizeHeight(12))
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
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
