//
//  SelectPairSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.01.2026.
//

import Kingfisher
import SwiftUI

struct SelectPairSheet: View {
    @EnvironmentObject var marketPlaceVM: MarketPlaceViewModel
    @EnvironmentObject var userVM: UserViewModel
    
    var isBuyMode: Bool = true
    var onSelect: (PairData) -> Void
    
    @State private var selectedTab: Int = 0
    @State private var searchText: String = ""
    private let tabs = ["Owned", "All", "USD", "ITEM"]
    
    init(isBuyMode: Bool = true, onSelect: @escaping (PairData) -> Void) {
        self.isBuyMode = isBuyMode
        self.onSelect = onSelect
        // Buy -> All (index 1), Sell -> Owned (index 0)
        self._selectedTab = State(initialValue: isBuyMode ? 1 : 0)
    }

    var filteredPairs: [PairData] {
        let tabFilteredList: [PairData]
        switch selectedTab {
        case 0:
            let ownedBaseItemIds = Set(userVM.userItems.map { $0.itemId })
            tabFilteredList = marketPlaceVM.pairs.filter { ownedBaseItemIds.contains($0.baseItemId) }
        case 1:
            tabFilteredList = marketPlaceVM.pairs
        case 2:
            tabFilteredList = marketPlaceVM.pairs.filter {
                $0.quoteAsset.contains("USD")
            }
        case 3:
            tabFilteredList = marketPlaceVM.pairs.filter {
                $0.quoteAsset.contains("ITEM")
            }
        default:
            tabFilteredList = marketPlaceVM.pairs
        }

        if searchText.isEmpty {
            return tabFilteredList
        } else {
            return tabFilteredList.filter { pair in
                pair.baseItemName.localizedCaseInsensitiveContains(searchText)
                    || pair.quoteAsset.localizedCaseInsensitiveContains(
                        searchText
                    )
            }
        }
    }
    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {

                PairSearchField(searchText: $searchText)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))
                // MARK: - Custom Picker
                HStack {
                    FilterChipsView(
                        selection: $selectedTab,
                        items: tabs
                    )
                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(10))

                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(.colorTextDark.opacity(0.05))

                // MARK: - List
                if marketPlaceVM.isLoading {
                    // Minimalizm: çıplak spinner yerine içerik-şekilli skeleton —
                    // gelecek listenin formunu önden gösterir (bağlamlı yükleme).
                    ScrollView {
                        LazyVStack(spacing: normalizeHeight(16)) {
                            ForEach(0..<6, id: \.self) { _ in
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .fill(.colorBlack.opacity(0.2))
                                    .frame(height: normalize(56))
                                    .shimmering()
                            }
                        }
                        .padding(.top, normalizeHeight(16))
                        .padding(.horizontal, normalizeWidth(16))
                    }
                    .allowsHitTesting(false)
                } else {
                    ScrollView {
                        LazyVStack(spacing: normalizeHeight(16)) {
                            if filteredPairs.isEmpty {
                                // Boş durum: pair listesi hiç yüklenememiş olabilir
                                // (ör. ağ hatası — getPairs sessizce errorMessage'a
                                // düşüyordu). Kullanıcıyı çıkmaza sokma: hatayı
                                // göster + yeniden dene.
                                VStack(spacing: normalizeHeight(12)) {
                                    Text(
                                        marketPlaceVM.errorMessage == nil
                                            ? "No items found."
                                            : "Pairs couldn't be loaded."
                                    )
                                    .font(.inter(14, weight: .semibold))
                                    .foregroundStyle(.colorTextDark)

                                    // Arama sonucu boşsa çıkmaz sokak bırakma.
                                    if !marketPlaceVM.pairs.isEmpty, !searchText.isEmpty {
                                        Text("Try a different search.")
                                            .font(.inter(12, weight: .regular))
                                            .foregroundStyle(.colorTextMutedDark)
                                    }

                                    if marketPlaceVM.pairs.isEmpty {
                                        Button {
                                            HapticManager.fire(.tap)
                                            marketPlaceVM.getPairs()
                                        } label: {
                                            Text("Try Again")
                                                .font(.inter(13, weight: .bold))
                                                .foregroundStyle(.colorTabBar)
                                                .padding(.horizontal, normalizeWidth(20))
                                                .padding(.vertical, normalizeHeight(8))
                                                .background(
                                                    Capsule().fill(Color.brandCyan)
                                                )
                                        }
                                    }
                                }
                                .padding(.top, 40)
                            } else {
                                ForEach(filteredPairs) { pair in
                                    Button {
                                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                        onSelect(pair)
                                    } label: {
                                        PairRowItem(pair: pair)
                                    }
                                }
                            }
                        }
                        .padding(.top, normalizeHeight(16))
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.bottom, normalizeHeight(40))
                    }
                    .scrollDismissesKeyboard(.immediately)
                }
            }
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.large])
    }
}

struct PairRowItem: View {
    let pair: PairData

    var body: some View {
        HStack {
            // Sol Taraf: İkon ve İsim
            KFImage(URL(string: pair.baseItemImageUrl))
                .placeholder {
                    Circle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(
                            width: normalizeWidth(32),
                            height: normalizeWidth(32)
                        )
                }
                .resizable()
                .fade(duration: 0.25)  // Yüklenince yumuşak geçiş
                .cacheOriginalImage()  // Resmi cache'le
                .aspectRatio(contentMode: .fill)
                .frame(width: normalizeWidth(32), height: normalizeWidth(32))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text("\(pair.baseItemName)/\(pair.quoteItemName ?? pair.quoteAsset)")
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(.white)
                Text("Vol: \(formatToShortNumber(pair.volume24h))")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark)
            }

            Spacer()

            // Sağ Taraf: Fiyat
            VStack(alignment: .trailing, spacing: 2) {
                Text(pair.lastPrice ?? "")
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.white)

                // Fiyat değişimi
                Text("\(pair.priceChange24h)%")
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(
                        pair.priceChange24h.contains("-")
                            ? Color.colorError : Color.colorPrimary1
                    )
            }
        }
        .padding(normalize(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(.colorBlack.opacity(0.2))
        )
    }
}
