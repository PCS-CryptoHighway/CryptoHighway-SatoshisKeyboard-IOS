//
//  Inventory.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct Inventory: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    var body: some View {
        ZStack {
            Color.colorTabBar
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                if userVM.isLoading {
                    ProgressView().tint(.colorPrimary2)
                        .padding(.top, normalizeHeight(20))
                } else if userVM.userItems.isEmpty {
                    Text("No Items Yet")
                        .font(.dmSans(normalize(14), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .padding(.top, normalizeHeight(20))
                } else {
                    ScrollView {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(userVM.userItems) { item in
                                InventoryPageItem(
                                    imageName: item.imageUrl,
                                    quantity: item.quantity,
                                    title: item.displayName,
                                    description: item.description,
                                    tierInfo: item.tierInfo
                                )
                            }
                        }
                    }
                    .padding(.top, normalizeHeight(20))
                    .padding(.bottom, normalizeHeight(60))
                }

                Spacer()
            }
        }
        .listenToLiveEquity(using: userVM)
        .onAppear {
            DispatchQueue.main.async {
                userVM.getUserItems()
            }
        }
    }
}

#Preview {
    Inventory()
        .environmentObject(UserViewModel())
}
