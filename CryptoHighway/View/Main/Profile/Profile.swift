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
    let source: MainTabView.SuiteMode
    @State private var solanaWalletSection: ProfileItem.Section = .wallet
    @State private var solanaWalletExpanded = false
    @State private var walletSection: ProfileItem.Section = .wallet
    @State private var walletExpanded = false
    @State private var tradeAskSection: ProfileItem.Section = .tradeAsk
    @State private var tradeAskExpanded = false
    @State private var inventorySection: ProfileItem.Section = .inventory
    @State private var inventoryExpanded = false
    @State private var friendsExpanded = false
    @State private var friendsSection: ProfileItem.Section = .friends
    @State private var notificationsExpanded = false
    @State private var notificationsSection: ProfileItem.Section =
        .notifications
    @State private var imageSelectionNumber = 0
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorBackgroundDark
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    ProfileHeader(username: authVM.user?.username ?? "Unknown")
                    {
                        router.pushSettings()
                    }

                    ScoreHeading()

                    ScrollView(showsIndicators: false) {
                        //MARK: CryptoHighway Akışı açıldığında gelecek.
                        //                        ProfileItem(
                        //                            itemImageName: "Link",
                        //                            itemTitle: "Connect Wallet",
                        //                            buttonVisible: true,
                        //                            color: source == .crypto
                        //                                ? .colorPrimary2 : .colorPrimary1,
                        //                            onAttach: {
                        //                                //MARK:
                        //                            },
                        //                            isExpanded: $solanaWalletExpanded,
                        //                            section: $solanaWalletSection,
                        //                            imageSelectionNumber: $imageSelectionNumber,
                        //                            onTapAction: {
                        //                                //MARK:
                        //                            }
                        //                        )
                        //                        .padding(.top, normalizeHeight(16))

                        //MARK: Wallet
                        ProfileItem(
                            itemImageName: "Wallet",
                            itemTitle: "0.00004 BTC",
                            buttonVisible: false,
                            isExpanded: $walletExpanded,
                            section: $walletSection,
                            imageSelectionNumber: $imageSelectionNumber,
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
                            isExpanded: $tradeAskExpanded,
                            section: $tradeAskSection,
                            imageSelectionNumber: $imageSelectionNumber,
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
                            isExpanded: $inventoryExpanded,
                            section: $inventorySection,
                            imageSelectionNumber: $imageSelectionNumber,
                            onTapAction: {
                                router.pushInventory()
                            }
                        )
                        .padding(.top, normalizeHeight(12))

                        ProfileItem(
                            itemImageName: "Users",
                            itemTitle: "Friends",
                            buttonVisible: false,
                            isExpanded: $friendsExpanded,
                            section: $friendsSection,
                            imageSelectionNumber: $imageSelectionNumber,
                            onTapAction: {
                                router.pushFriends()
                            }
                        )
                        .padding(.top, normalizeHeight(12))

                        ProfileItem(
                            itemImageName: "email",
                            itemTitle: "Notifications",
                            buttonVisible: false,
                            isExpanded: $notificationsExpanded,
                            section: $notificationsSection,
                            imageSelectionNumber: $imageSelectionNumber
                        ) {
                            router.pushNotificationsScreen()
                        }
                        .padding(.top, normalizeHeight(12))

                    }
                    Spacer()
                }
            }
            .onAppear {
                authVM.getAuthUser()
            }
        }
    }
}

#Preview {
    Profile(source: .crypto)
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(StoreItemsViewModel())
        .environmentObject(FriendsViewModel())
}
