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
    let source: MainTabView.SuiteMode

    @StateObject private var vm = ProfileViewModel()

    var body: some View {

        ZStack {
            Color.colorBackgroundDark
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
        .onAppear(perform: setupView)
    }
}

#Preview {
    Profile(source: .crypto)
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

            //MARK: Wallet
            ProfileItem(
                itemImageName: "Wallet",
                itemTitle:
                    "\(formattedPrice(userVM.wallet?.btcBalance ?? "0")) BTC",
                buttonVisible: false,
                isExpandable: true,
                isExpanded: $vm.walletExpanded,
                section: vm.walletSection,
                onTapAction: {
                    router.pushWallet()
                }
            )
            .padding(.top, normalizeHeight(12))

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
            ) {
                router.pushNotificationsScreen()
            }
            .padding(.top, normalizeHeight(12))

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
            friendsVM.loadFirstPage()
        }
    }
}
