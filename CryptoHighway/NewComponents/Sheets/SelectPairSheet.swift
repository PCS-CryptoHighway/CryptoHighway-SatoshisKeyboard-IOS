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
    var onSelect: (PairData) -> Void
    @State private var selectedTab: Int = 0
    @State private var searchText: String = ""
    private let tabs = ["All", "USD", "ITEM"]

    var filteredPairs: [PairData] {
        let tabFilteredList: [PairData]
        switch selectedTab {
        case 1:
            tabFilteredList = marketPlaceVM.pairs.filter {
                $0.quoteAsset.contains("USD")
            }
        case 2:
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
                    .foregroundStyle(Color(hex: "FFFFFF").opacity(0.05))

                // MARK: - List
                if marketPlaceVM.isLoading {
                    ProgressView()
                        .tint(.white)
                        .frame(maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: normalizeHeight(16)) {
                            ForEach(filteredPairs) { pair in
                                Button {
                                    onSelect(pair)
                                } label: {
                                    PairRowItem(pair: pair)
                                }
                            }
                        }
                        .padding(.top, normalizeHeight(16))
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.bottom, normalizeHeight(40))  // Alt boşluk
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
                Text("\(pair.baseItemName)/\(pair.quoteAsset)")
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(.white)
                Text("Vol: \(formatToShortNumber(pair.volume24h))")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color(hex: "787D8F"))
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
                            ? Color.red : Color.green
                    )
            }
        }
        .padding(normalize(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color(hex: "031822"))
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}
