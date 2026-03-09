//
//  MerchantItems.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.09.2025.
//

import SwiftUI

struct MerchantItems: View {
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    var games: [GameModel]
    @Binding var selectedSearchIndex: Int
    @Binding var searchText: String
    @Binding var sort: String
    @Binding var selectedItem: StoreItem?
    var ownerItem: Bool = false

    var body: some View {
        ScrollView {
            if storeItemsVM.isLoadingFirstPage && storeItemsVM.items.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, normalizeHeight(50))
            } else if let error = storeItemsVM.itemsError,
                storeItemsVM.items.isEmpty
            {
                VStack(spacing: normalizeHeight(16)) {
                    Text(error)
                        .font(.dmSans(normalize(14), weight: .medium))
                        .foregroundStyle(.colorError)
                        .multilineTextAlignment(.center)

                    Button("Retry") {
                        updateFilterAndLoad(force: true)
                    }
                    .font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(.colorPrimary1)
                }
                .padding(.top, normalizeHeight(24))
            } else if storeItemsVM.items.isEmpty {
                Text("No Items Found")
                    .font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark)
                    .padding(.top, normalizeHeight(50))
            } else {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(storeItemsVM.items) { item in
                        Button {
                            selectedItem = item
                        } label: {
                            ItemView(
                                item: item,
                                ownerItem: FirebaseAuthService.shared
                                    .currentUser?.uid == item.sellerId
                            )
                        }
                        .onAppear {
                            DispatchQueue.main.async {
                                if item.id
                                    == storeItemsVM.items.suffix(5).first?.id
                                {
                                    storeItemsVM.loadMore()
                                }
                            }
                        }
                    }

                    // Load More Indicator
                    if storeItemsVM.isLoadingMore {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Loading more...")
                                .font(.dmSans(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextMutedDark)
                        }
                        .padding(.vertical, normalizeHeight(16))
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(20))
            }
        }
        .refreshable {
            updateFilterAndLoad(force: true)
        }
        .onAppear {
            DispatchQueue.main.async {
                updateFilterAndLoad()
            }
        }
        .onChange(of: searchText) { oldValue, newValue in
            // Search text değiştiğinde yeni arama yap
            storeItemsVM.searchText = newValue.isEmpty ? nil : newValue
            storeItemsVM.refresh()
        }
        .onChange(of: sort) { oldValue, newValue in
            storeItemsVM.sort = newValue.isEmpty ? nil : newValue
            storeItemsVM.refresh()
        }
        .onChange(of: selectedSearchIndex) { oldValue, newValue in
            updateFilterAndLoad()
        }
        .onChange(of: games.count) { oldValue, newValue in
            if selectedSearchIndex > 0 {
                updateFilterAndLoad()
            }
        }
    }

    private func updateFilterAndLoad(force: Bool = false) {
        storeItemsVM.searchText = searchText.isEmpty ? nil : searchText
        storeItemsVM.sort = sort.isEmpty ? nil : sort

        // GAME ID BELİRLEME MANTIĞI
        // Index 0 -> "All" -> gameId = nil
        // Index 1 -> games[0]
        if selectedSearchIndex == 0 {
            storeItemsVM.gameId = nil
        } else if selectedSearchIndex - 1 < games.count {
            storeItemsVM.gameId = games[selectedSearchIndex - 1].id
        } else {
            storeItemsVM.gameId = nil
        }

        if force {
            storeItemsVM.refresh()
        } else {
            storeItemsVM.loadFirstPage()
        }
    }
}
