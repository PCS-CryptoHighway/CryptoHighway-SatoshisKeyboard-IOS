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
    var body: some View {
        ZStack {
            Color.colorTabBar
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Header(pageName: "Inventory") {
                    router.pop()
                }

                ScoreHeading()

                ArrowLeft(action: {
                    router.pop()
                })
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(16))

                if userVM.isLoading {
                    ProgressView().tint(.colorPrimary2)
                } else if userVM.userItems.isEmpty {
                    Text("No Items Yet")
                        .font(.dmSans(normalize(14), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                } else {
                    ScrollView {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(userVM.userItems) { item in
                                InventoryPageItem(
                                    imageName: item.imageUrl,
                                    quantity: item.quantity,
                                    title: item.name,
                                    description: item.description
                                )
                            }
                        }
                    }
                    .padding(.top, normalizeHeight(16))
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
