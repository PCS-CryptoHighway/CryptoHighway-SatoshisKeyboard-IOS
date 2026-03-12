//
//  Profile.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.10.2025.
//

import SwiftUI

struct Profile: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var friendsVM: FriendsViewModel
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    let context: PageContext

    @StateObject private var vm = ProfileViewModel()

    var body: some View {

        ZStack {
            Color.colorTabBar
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ProfileHeader(username: authVM.user?.username ?? "Unknown") {
                    router.pushSettings()
                }

                ScoreHeading()

                scrollContent()

                Spacer()
            }
        }
        .listenToLiveEquity(using: userVM)
        .onAppear(perform: setupView)
    }
}

#Preview {
    Profile(context: .terminal)
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(StoreItemsViewModel())
        .environmentObject(FriendsViewModel())
        .environmentObject(SignalViewModel())
}

extension Profile {
    //MARK: ScrollView
    private func scrollContent() -> some View {
        ScrollView(showsIndicators: false) {

//            //MARK: Wallet
//            ProfileItem(
//                itemImageName: "Wallet",
//                itemTitle:
//                    "\(formattedPrice(userVM.wallet?.btcBalance ?? "0")) BTC",
//                buttonVisible: false,
//                isExpandable: true,
//                isExpanded: $vm.walletExpanded,
//                section: vm.walletSection,
//                onTapAction: {
//                    router.pushWallet()
//                }
//            )
//            .padding(.top, normalizeHeight(12))

            //MARK: Trade / Ask
            ProfileItem(
                itemImageName: "CalendarBlank",
                itemTitle: "Sales / Bid",
                buttonVisible: false,
                isExpanded: $vm.tradeAskExpanded,
                section: vm.tradeAskSection,
                onTapAction: {
                    //MARK: Navigate to Trade
                    router.pushTrade()
                }
            )
            .padding(.top, normalizeHeight(12))

            //MARK: Inventory
            ProfileItem(
                itemImageName: "Storefront",
                itemTitle: "Inventory",
                buttonVisible: false,
                isExpanded: $vm.inventoryExpanded,
                section: vm.inventorySection,
                onTapAction: {
                    router.pushInventory()
                }
            )
            .padding(.top, normalizeHeight(12))

            ProfileItem(
                itemImageName: "Users",
                itemTitle: "Friends",
                buttonVisible: false,
                isExpanded: $vm.friendsExpanded,
                section: vm.friendsSection,
                onTapAction: {
                    router.pushFriends()
                }
            )
            .padding(.top, normalizeHeight(12))

            ProfileItem(
                itemImageName: "email",
                itemTitle: "Notifications",
                buttonVisible: false,
                isExpanded: $vm.notificationsExpanded,
                section: vm.notificationsSection,
                badgeCount: userVM.unreadNotificationCount
            ) {
                router.pushNotificationsScreen()
            }
            .padding(.top, normalizeHeight(12))
            .onChange(of: vm.notificationsExpanded) { _, isExpanded in
                if isExpanded {
                    markPreviewNotificationsAsRead()
                }
            }

        }
    }

    //MARK: OnAppear
    private func setupView() {
        DispatchQueue.main.async {
            authVM.getAuthUser()
            storeItemsVM.loadUserStoreItemsFirstPage()
            storeItemsVM.loadUserBidsFirstPage()
            userVM.getUserItems()
            userVM.getUserNotifications(forceRefresh: true)
            userVM.getUnreadNotificationCount()
            friendsVM.loadFirstPage()
        }
    }

    // MARK: - Helper Logic
    private func markPreviewNotificationsAsRead() {
        let previewItems = userVM.notificationsItems.prefix(3)
        for item in previewItems {
            userVM.readNotification(id: item.id)
        }
    }
}
