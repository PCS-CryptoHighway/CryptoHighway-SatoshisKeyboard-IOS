//
//  Notifications.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.11.2025.
//

import SwiftUI

struct Notifications: View {
    @EnvironmentObject private var router: MainFlowRouter
    @State private var selectedTab: Int = 0

    private let tabs = [
        "All", "MarketPlace", "Trade", "Social", "System", "Marketing",
    ]

    private var headerTitle: String {
        let selected = tabs[selectedTab]
        return selected == "All"
            ? "All Notifications" : "\(selected) Notifications"
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorBackgroundDark.ignoresSafeArea()

                VStack(spacing: 0) {
                    Header(pageName: "Notifications") { router.pop() }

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

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: normalizeWidth(8)) {
                            ForEach(tabs.indices, id: \.self) { i in
                              
                                Button(action: {
                                    selectedTab = i
                                }) {
                                    ZStack {

                                        Text(tabs[i])
                                            .font(
                                                .dmSans(
                                                    normalize(12),
                                                    weight: selectedTab
                                                        == i ? .bold : .regular
                                                )
                                            )
                                            .foregroundStyle(selectedTab == i ? .colorSurfaceDark3 : .colorTextDark)
                                            .padding(.vertical, normalizeHeight(2))
                                            .padding(.horizontal, normalizeHeight(10))
                                            .background{
                                                RoundedRectangle(
                                                    cornerRadius: normalize(4)
                                                )     .foregroundStyle(selectedTab == i ? .colorTextDark : .colorSurfaceDark3)
                                            }
                                    }
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))
                    }

                    HStack {
                        Text(headerTitle)
                            .font(.dmSans(normalize(20), weight: .bold))
                            .foregroundStyle(.colorTextDark)

                        Spacer()

                        Text("Mark all as read")
                            .font(.dmSans(normalize(12), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))

                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            NotificationsItem(
                                imageName: "Users",
                                notificationName: "Social",
                                title: "Friends",
                                isInteractive: true,
                                description:
                                    "@yusufsonmez wants to be your friend"
                            )

                            NotificationsItem(
                                imageName: "Storefront",
                                notificationName: "MarketPlace",
                                title: "Item",
                                isInteractive: false,
                                description: "There is a sale on this item"
                            )

                            NotificationsItem(
                                imageName: "Users",
                                notificationName: "Social",
                                title: "Friends",
                                isInteractive: true,
                                description:
                                    "@yusufsonmez wants to be your friend"
                            )

                            NotificationsItem(
                                imageName: "CalendarBlank",
                                notificationName: "Trade",
                                title: "Trade",
                                isInteractive: true,
                                description: "Someone wants to trade with you"
                            )

                            NotificationsItem(
                                imageName: "Users",
                                notificationName: "Social",
                                title: "Friends",
                                isInteractive: true,
                                description:
                                    "@yusufsonmez wants to be your friend"
                            )

                            NotificationsItem(
                                imageName: "Storefront",
                                notificationName: "MarketPlace",
                                title: "Item",
                                isInteractive: false,
                                description: "There is a sale on this item"
                            )

                            NotificationsItem(
                                imageName: "Users",
                                notificationName: "Social",
                                title: "Friends",
                                isInteractive: true,
                                description:
                                    "@yusufsonmez wants to be your friend"
                            )

                            NotificationsItem(
                                imageName: "openPackage",
                                notificationName: "Trade",
                                title: "Trade",
                                isInteractive: true,
                                description: "Someone wants to trade with you"
                            )
                        }
                    }
                    .padding(.top, normalizeHeight(16))

                    Spacer()
                }
            }
        }
    }
}

#Preview {
    Notifications()
        .environmentObject(UserViewModel())
}
