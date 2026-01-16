//
//  Notifications.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.11.2025.
//

import SwiftUI

struct Notifications: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var userVM: UserViewModel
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

                                    Text(LocalizedStringKey(tabs[i]))
                                        .font(
                                            .dmSans(
                                                normalize(12),
                                                weight: selectedTab
                                                    == i ? .bold : .regular
                                            )
                                        )
                                        .foregroundStyle(
                                            selectedTab == i
                                                ? .colorSurfaceDark3
                                                : .colorTextDark
                                        )
                                        .padding(
                                            .vertical,
                                            normalizeHeight(2)
                                        )
                                        .padding(
                                            .horizontal,
                                            normalizeHeight(10)
                                        )
                                        .background {
                                            RoundedRectangle(
                                                cornerRadius: normalize(4)
                                            ).foregroundStyle(
                                                selectedTab == i
                                                    ? .colorTextDark
                                                    : .colorSurfaceDark3
                                            )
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
                    Text(LocalizedStringKey(headerTitle))
                        .font(.dmSans(normalize(20), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    Button {
                        userVM.readAllNotifications()
                    } label: {
                        Text("Mark all as read")
                            .font(.dmSans(normalize(12), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                    }
                    .disabled(userVM.isNotificationsLoading)
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(16))

                if userVM.isNotificationsLoading {
                    ProgressView().tint(.colorPrimary2)
                        .padding(.top, normalizeHeight(12))
                } else if userVM.notificationsItems.isEmpty {
                    VStack {
                        Text("No notifications yet")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark)

                        Text(
                            "You will see notifications here when they are any"
                        )
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(4))
                    }
                    .padding(.top, normalizeHeight(16))
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(
                                Array(userVM.notificationsItems)
                            ) { item in
                                NotificationsItem(
                                    imageName: "Users",
                                    notificationName: "Social",
                                    title: item.title,
                                    description: item.body,
                                    isDetail: true
                                )
                                .onTapGesture {
                                    handleNotificationTap(item)
                                }
                            }
                        }
                    }
                    .padding(.top, normalizeHeight(16))
                    .padding(.bottom, normalizeHeight(60))
                    .refreshable {
                        userVM.getUserNotifications(forceRefresh: true)
                        userVM.getUnreadNotificationCount()
                    }
                }

                Spacer()
            }
        }
        .onAppear {
            DispatchQueue.main.async {
                userVM.getUserNotifications()
                userVM.getUnreadNotificationCount()
            }
        }
    }

    private func handleNotificationTap(_ item: NotificationsData) {
        userVM.readNotification(id: item.id)
    }
}

#Preview {
    Notifications()
        .environmentObject(AuthViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(NotificationsDevicesViewModel())
}
