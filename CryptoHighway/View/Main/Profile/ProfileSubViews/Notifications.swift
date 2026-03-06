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
    @State private var selectedTab: NotificationType = .all

    private var headerTitle: String {
        return selectedTab == .all
            ? "All Notifications"
            : "\(selectedTab.title) Notifications"
    }

    private var filteredNotifications: [NotificationsData] {
        if selectedTab == .all {
            return Array(userVM.notificationsItems)
        } else {
            return userVM.notificationsItems.filter { item in
                return item.topic.uppercased() == selectedTab.rawValue
            }
        }
    }

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Arrow_Header(title: "Notifications") {
                        router.pop()
                    }

                    if userVM.isNotificationsLoading
                        || !userVM.notificationsItems.isEmpty
                    {
                        Button {
                            hapticFeedback()
                            userVM.readAllNotifications()
                        } label: {
                            Text("Read All")
                                .font(.inter(normalize(12), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.6))
                                .padding(.vertical, normalizeHeight(8.5))
                                .padding(.horizontal, normalizeWidth(12))
                                .background(
                                    RoundedRectangle(
                                        cornerRadius: normalize(12)
                                    )
                                    .foregroundStyle(
                                        .colorTextDark.opacity(0.05)
                                    )
                                )
                        }

                        Button {
                            hapticFeedback()
                            //MARK: Delete Notifications
                        } label: {
                            Image("delete")
                                .resizable()
                                .frame(
                                    width: normalizeWidth(20),
                                    height: normalizeWidth(20)
                                )
                                .padding(.vertical, normalizeHeight(6))
                                .padding(.horizontal, normalizeHeight(10))
                                .background(
                                    RoundedRectangle(
                                        cornerRadius: normalize(12)
                                    )
                                    .foregroundStyle(
                                        Color(hex: "FB2C36").opacity(0.1)
                                    )
                                )
                        }
                    }
                }

                if userVM.isNotificationsLoading
                    || !userVM.notificationsItems.isEmpty
                {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(NotificationType.allCases) { type in
                                Button(action: {
                                    selectedTab = type
                                }) {
                                    Text(LocalizedStringKey(type.title))
                                        .font(
                                            .inter(
                                                normalize(12),
                                                weight: .medium
                                            )
                                        )
                                        .foregroundStyle(
                                            selectedTab == type
                                                ? Color(hex: "20FFEA")
                                                : .colorTextDark.opacity(0.6)
                                        )
                                        .padding(
                                            .vertical,
                                            normalizeHeight(8.5)
                                        )
                                        .padding(
                                            .horizontal,
                                            normalizeWidth(12)
                                        )
                                        .background(
                                            RoundedRectangle(
                                                cornerRadius: normalize(16)
                                            )
                                            .foregroundStyle(
                                                selectedTab == type
                                                    ? Color(hex: "20FFEA")
                                                        .opacity(
                                                            0.2
                                                        )
                                                    : .clear
                                            )
                                        )
                                }
                            }
                        }
                    }
                    .padding(.vertical, normalizeHeight(2))
                    .padding(.horizontal, normalizeWidth(2))
                    .background {
                        RoundedRectangle(
                            cornerRadius: normalize(16)
                        )
                        .foregroundStyle(
                            Color(hex: "000000").opacity(0.2)
                        )
                    }
                    .padding(.top, normalizeHeight(12))
                }  // end if notifications not empty

                if userVM.isNotificationsLoading {
                    ProgressView().tint(.colorPrimary2)
                        .padding(.top, normalizeHeight(12))
                } else if userVM.notificationsItems.isEmpty {
                    Spacer()
                    VStack {
                        Image("notification-fill")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(Color(hex: "20FFEA"))
                            .frame(
                                width: normalizeWidth(40),
                                height: normalizeWidth(40)
                            )
                            .padding(normalize(12))
                            .background(
                                Circle()
                                    .foregroundStyle(
                                        Color(hex: "20FFEA").opacity(0.2)
                                    )
                            )

                        Text("You Have No Notifications Yet")
                            .font(.inter(normalize(17), weight: .semibold))
                            .foregroundStyle(.colorTextDark)
                            .padding(.top, normalizeHeight(24))

                        Text(
                            "You will see notifications here when they are any"
                        )
                        .font(.inter(normalize(13), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .padding(.top, normalizeHeight(1))
                        .padding(.bottom, normalizeHeight(24))
                        .overlay(
                            alignment: .bottom,
                            content: {
                                Rectangle()
                                    .frame(height: 1)
                                    .foregroundStyle(
                                        .colorTextDark.opacity(0.1)
                                    )
                            }
                        )
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(
                                filteredNotifications
                            ) { item in
                                let notificationType =
                                    NotificationType(
                                        rawValue: item.topic.uppercased()
                                    ) ?? .system
                                NotificationsItem(
                                    imageName: notificationType.iconName,
                                    notificationName: item.topic,
                                    sentAt: item.sentAt,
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
            .padding(.horizontal, normalizeWidth(16))
        }
        .listenToLiveEquity(using: userVM)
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
