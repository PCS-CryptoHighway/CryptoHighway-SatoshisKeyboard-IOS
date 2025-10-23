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
    
    var body: some View {
        ScrollView {
            if vm.isLoadingFirstPage && vm.items.isEmpty{
                ProgressView()
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, normalizeHeight(50))
            } else if let error = vm.itemsError, vm.items.isEmpty{
                VStack(spacing: normalizeHeight(16)) {
                    Text(error)
                        .font(.dmSans(normalize(14), weight: .medium))
                        .foregroundStyle(.colorError)
                        .multilineTextAlignment(.center)
                    
                    Button("Retry") {
                        vm.loadFirstPage(forceRefresh: true)
                    }
                    .font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(.colorPrimary1)
                }
                .padding(.top, normalizeHeight(24))
            }else if vm.items.isEmpty {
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
                                vm.loadMore()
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
            vm.refresh()
        }
        .onAppear {
            vm.searchText = searchText.isEmpty ? nil : searchText
            vm.sort = sort.isEmpty ? nil : sort
            vm.loadFirstPage()
        }
        .onChange(of: searchText) { oldValue, newValue in
            // Search text değiştiğinde yeni arama yap
            vm.searchText = newValue.isEmpty ? nil : newValue
            vm.refresh()
        }
        .onChange(of: sort) { oldValue, newValue in
            vm.sort = newValue.isEmpty ? nil : newValue
            vm.refresh()
        }
    }
}

