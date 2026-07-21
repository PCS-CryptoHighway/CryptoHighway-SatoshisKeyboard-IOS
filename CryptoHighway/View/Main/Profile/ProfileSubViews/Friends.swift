//
//  Friends.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 21.10.2025.
//

import SwiftUI

struct Friends: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var friendsVM: FriendsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showDelete: Bool = false
    @State private var showDeleteSuccess: Bool = false
    @State private var selection: Int = 0

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                UnderlineSegmentedPicker(
                    selection: $selection,
                    items: ["Friends", "Requests"]
                )
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(20))

                if selection == 0 {
                    if friendsVM.isLoadingFirstPage
                        && friendsVM.friends.isEmpty
                    {
                        ProgressView()
                            .tint(.colorPrimary2)
                            .padding(.top, normalizeHeight(16))
                    } else if let err = friendsVM.errorMessage,
                        friendsVM.friends.isEmpty
                    {
                        VStack(spacing: normalizeHeight(8)) {
                            Text(err)
                                .font(
                                    .dmSans(normalize(14), weight: .medium)
                                )
                                .foregroundStyle(.red)
                                .padding(.top, normalizeHeight(16))
                            Button("Retry") {
                                friendsVM.loadFirstPage(forceRefresh: true)
                            }
                            .font(.dmSans(normalize(14), weight: .semibold))
                            .foregroundStyle(.colorPrimary2)
                        }
                    } else if friendsVM.friends.isEmpty {
                        Image("Users")
                            .resizable()
                            .renderingMode(.template)
                            .frame(
                                width: normalizeWidth(30),
                                height: normalizeWidth(30)
                            )
                            .foregroundStyle(.colorTextMutedDark)
                            .padding(.top, normalizeHeight(16))

                        Text("No friends yet")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark2)
                            .padding(.top, normalizeHeight(8))

                        Text(
                            "Add the players you meet so you can\n find each other faster."
                        )
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(8))
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: normalizeHeight(8)) {
                                ForEach(friendsVM.friends) { friends in
                                    FriendsDetailItem(
                                        username: friends.username,
                                        avatarUrl: friends.avatarUrl
                                    ) {
                                        showDelete = true
                                    }
                                    .onAppear {
                                        DispatchQueue.main.async {
                                            if friends.id
                                                == friendsVM.friends.suffix(
                                                    3
                                                )
                                                .first?.id
                                            {
                                                friendsVM.loadMore()
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.top, normalizeHeight(16))
                    }
                } else {
                    if friendsVM.isLoadingRequestFirstPage
                        && friendsVM.requests.isEmpty
                    {
                        ProgressView()
                            .tint(.colorPrimary2)
                            .padding(.top, normalizeHeight(16))
                    } else if let err = friendsVM.requestErrorMessage,
                        friendsVM.requests.isEmpty
                    {
                        VStack(spacing: normalizeHeight(8)) {
                            Text(err)
                                .font(
                                    .dmSans(normalize(14), weight: .medium)
                                )
                                .foregroundStyle(.red)
                                .padding(.top, normalizeHeight(16))
                            Button("Retry") {
                                friendsVM.loadRequestFirstPage(
                                    forceRefresh: true
                                )
                            }
                            .font(.dmSans(normalize(14), weight: .semibold))
                            .foregroundStyle(.colorPrimary2)
                        }
                    } else if friendsVM.requests.isEmpty {
                        Image("Users")
                            .resizable()
                            .renderingMode(.template)
                            .frame(
                                width: normalizeWidth(30),
                                height: normalizeWidth(30)
                            )
                            .foregroundStyle(.colorTextMutedDark)
                            .padding(.top, normalizeHeight(16))

                        Text("No requests yet")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark2)
                            .padding(.top, normalizeHeight(8))

                        Text(
                            "You will see your requests here once someone invites you."
                        )
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(8))
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: normalizeHeight(8)) {
                                ForEach(friendsVM.requests) { request in
                                    FriendsRequestDetailItem(
                                        username: request.username,
                                        avatarUrl: request.avatarUrl,
                                        acceptAction: {
                                            // Bağ anı sessiz kalmasın — bağlantı imzası.
                                            SFXManager.shared.playEnhanced(.win, haptic: .successPop)
                                            friendsVM.acceptRequest(
                                                id: request.id
                                            )
                                        },
                                        rejectAction: {
                                            friendsVM.rejectRequest(
                                                id: request.id
                                            )
                                        }
                                    )
                                    .onAppear {
                                        DispatchQueue.main.async {
                                            if request.id
                                                == friendsVM.requests
                                                .suffix(3)
                                                .first?.id
                                            {
                                                friendsVM.loadRequestsMore()
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.top, normalizeHeight(16))
                        .padding(.bottom, normalizeHeight(60))
                    }
                }

                Spacer()

            }
        }
        .listenToLiveEquity(using: userVM)
        .onAppear {
            DispatchQueue.main.async {
                friendsVM.loadFirstPage()
                friendsVM.loadRequestFirstPage()
            }
        }
        .sheet(
            isPresented: $showDelete,
            content: {
                DeleteItemSheet(
                    title: "Remove friend?",
                    description:
                        "You’ll no longer see this player in your friends list.",
                    action: {
                        //MARK: Delete Friend
                    }
                )
            }
        )
        .sheet(isPresented: $showDeleteSuccess) {
            Image_TextSheet(
                imageName: "success-2",
                text: "Removed from your friends list."
            )
            .presentationDragIndicator(.visible)
            .presentationDetents([.height(normalizeHeight(212))])
        }
        .pageTitle("Friends")
    }
}

#Preview {
    Friends()
        .environmentObject(UserViewModel())
        .environmentObject(FriendsViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(AuthViewModel())
}
