//
//  MerchantItems.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.09.2025.
//

import SwiftUI

struct MerchantItems: View {
    @ObservedObject var vm = StoreItemsViewModel()
    @Binding var searchText: String
    @Binding var sort: String
    @Binding var selectedItem: StoreItem?
    var ownerItem: Bool = false
    private func refreshItems() async {
        await MainActor.run {
            vm.refreshItems(searchText: searchText.isEmpty ? nil : searchText)
        }
        
        // Refresh işlemi tamamlanana kadar bekle
        while vm.isLoading {
            try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 saniye
        }
    }
    
    var body: some View {
        ScrollView {
            if vm.isLoading{
                ProgressView()
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, normalizeHeight(50))
            } else if let error = vm.errorMessage{
                VStack(spacing: normalizeHeight(16)) {
                    Text(error)
                        .font(.dmSans(normalize(14), weight: .medium))
                        .foregroundStyle(.colorError)
                        .multilineTextAlignment(.center)
                    
                    Button("Retry") {
                        vm.getStoreItems(searchText: searchText.isEmpty ? nil : searchText)
                    }
                    .font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(.colorPrimary1)
                }
                .padding(.top, normalizeHeight(24))
            }else if vm.items.isEmpty && !vm.isLoading{
                Text("No Items Found")
                    .font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark)
                    .padding(.top, normalizeHeight(50))
            } else {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(vm.items) { item in
                        Button {
                            selectedItem = item
                        } label: {
                            Item(item: item, ownerItem: FirebaseAuthService.shared.currentUser?.uid == item.sellerId)
                        }
                        .onAppear {
                            if item.id == vm.items.suffix(3).first?.id {
                                vm.loadMoreItems(searchText: searchText.isEmpty ? nil : searchText)
                            }
                        }
                    }
                    
                    // Load More Indicator
                    if vm.isLoadingMore {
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
            // Pull-to-refresh
            await refreshItems()
        }
        .onAppear {
            vm.getStoreItems(searchText: searchText.isEmpty ? nil : searchText)
        }
        .onChange(of: searchText) { oldValue, newValue in
            // Search text değiştiğinde yeni arama yap
            vm.refreshItems(searchText: newValue.isEmpty ? nil : newValue)
        }
        .onChange(of: sort) { oldValue, newValue in
            vm.refreshItems(sort: newValue.isEmpty ? nil : newValue)
        }
    }
}

