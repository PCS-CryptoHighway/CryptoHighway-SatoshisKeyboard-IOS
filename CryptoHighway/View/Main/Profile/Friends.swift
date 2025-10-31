//
//  Friends.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 21.10.2025.
//

import SwiftUI

struct Friends: View {
    @EnvironmentObject private var router: MainFlowRouter
    @StateObject private var friendsViewModel = FriendsViewModel()
    @StateObject private var userVM = UserViewModel()
    @State private var showDelete: Bool = false
    @State private var showDeleteSuccess: Bool = false
    var body: some View {
        GeometryReader { geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack(spacing: 0){
                    Header(pageName: "Friends") {
                        router.pop()
                    }
                    
                    ScoreHeading()
                        .environmentObject(userVM)
                    
                    ArrowLeft {
                        router.pop()
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))
                    
                    if  friendsViewModel.isLoadingFirstPage && friendsViewModel.friends.isEmpty{
                        ProgressView()
                            .tint(.colorPrimary2)
                            .padding(.top, normalizeHeight(16))
                    }else if let err = friendsViewModel.errorMessage, friendsViewModel.friends.isEmpty{
                        VStack(spacing: normalizeHeight(8)) {
                            Text(err)
                                .font(.dmSans(normalize(14), weight: .medium))
                                .foregroundStyle(.red)
                                .padding(.top, normalizeHeight(16))
                            Button("Retry") { friendsViewModel.loadFirstPage(forceRefresh: true) }
                                .font(.dmSans(normalize(14), weight: .semibold))
                                .foregroundStyle(.colorPrimary2)
                        }
                    }else if friendsViewModel.friends.isEmpty{
                        Image("Users")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: normalizeWidth(30), height: normalizeWidth(30))
                            .foregroundStyle(.colorTextMutedDark)
                            .padding(.top, normalizeHeight(16))
                        
                        Text("No friends yet")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark2)
                            .padding(.top, normalizeHeight(8))
                        
                        Text("Add players you meet to unlock matchmaking\n bonuses and team up faster.")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark2)
                            .multilineTextAlignment(.center)
                            .padding(.top, normalizeHeight(8))
                    }else {
                        ScrollView(showsIndicators: false){
                            LazyVStack(spacing: normalizeHeight(8)){
                                ForEach(friendsViewModel.friends) { friends in
                                    FriendsDetailItem(username: friends.username) {
                                        showDelete = true
                                    }
                                    .onAppear{
                                        if friends.id == friendsViewModel.friends.suffix(3).first?.id {
                                            friendsViewModel.loadMore()
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.top, normalizeHeight(16))
                    }
                
                    
                    Spacer()
                    
                }
            }
            .task {
                friendsViewModel.loadFirstPage()
            }
            .sheet(isPresented: $showDelete, content: {
                DeleteItemSheet(title: "Remove friend?", description: "You’ll no longer see this player in your friends list.", action: {
                    //MARK: Delete Friend
                })
                .presentationDragIndicator(.visible)
            })
            .sheet(isPresented: $showDeleteSuccess) {
                Image_TextSheet(imageName: "success-2", text: "Removed from your friends list.")
                .presentationDragIndicator(.visible)
                .presentationDetents([.height(normalizeHeight(212))])
            }
        }
    }
}

#Preview {
    Friends()
}
