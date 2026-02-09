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
                        // Enum üzerinden döngü kuruyoruz
                        ForEach(NotificationType.allCases) { type in
                            Button(action: {
                                selectedTab = type
                            }) {
                                ZStack {
                                    Text(LocalizedStringKey(type.title))  // Enum title kullanılıyor
                                        .font(
                                            .dmSans(
                                                normalize(12),
                                                weight: selectedTab == type
                                                    ? .bold : .regular
                                            )
                                        )
                                        .foregroundStyle(
                                            selectedTab == type
                                                ? .colorSurfaceDark3
                                                : .colorTextDark
                                        )
                                        .padding(.vertical, normalizeHeight(2))
                                        .padding(
                                            .horizontal,
                                            normalizeHeight(10)
                                        )
                                        .background {
                                            RoundedRectangle(
                                                cornerRadius: normalize(4)
                                            )
                                            .foregroundStyle(
                                                selectedTab == type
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
                                filteredNotifications
                            ) { item in
                                let notificationType = NotificationType(rawValue: item.topic.uppercased()) ?? .system
                                NotificationsItem(
                                    imageName: notificationType.iconName,
                                    notificationName: item.topic,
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
