//
//  MerchantSearchFilter.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct MerchantSearchFilter: View {
    var games: [GameModel]

    @Binding var selectedSearchIndex: Int
    @Binding var sort: String
    @Binding var showSearch: Bool
    @Binding var searchText: String
    @FocusState.Binding var isFocused: Bool

    var body: some View {
        HStack(spacing: normalizeWidth(4)) {

            // MARK: - Scrollable Content (Filters or Search Field)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: normalizeWidth(4)) {
                    if showSearch {
                        // Search Field Area
                        HStack(spacing: normalizeWidth(8)) {
                            Button {
                                withAnimation {
                                    showSearch = false
                                    isFocused = false
                                    searchText = ""  // Optional: Clear text on close
                                }
                            } label: {
                                Image("MagnifyingGlass")
                                    .resizable()
                                    .renderingMode(.template)
                                    .frame(
                                        width: normalizeWidth(20),
                                        height: normalizeWidth(20)
                                    )
                                    .foregroundStyle(.colorTextMutedDark)
                            }

                            TextField(
                                "",
                                text: $searchText,
                                prompt: Text("Search...")
                                    .foregroundStyle(.colorTextMutedDark)
                            )
                            .font(.dmSans(normalize(14), weight: .regular))
                            .foregroundStyle(.colorTextDark)
                            .focused($isFocused)
                        }
                        .padding(.horizontal, normalizeWidth(12))
                        .padding(.vertical, normalizeHeight(2))
                        // Dynamic width or fixed based on design needs
                        .frame(width: normalizeWidth(300))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(6))
                                .foregroundStyle(.colorSurfaceDark)
                        )
                    } else {
                        // Filter Buttons
                        ForEach(0..<(games.count + 1), id: \.self) { i in
                            Button(action: {
                                selectedSearchIndex = i
                            }) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: normalize(4))
                                        .frame(
                                            width: normalizeWidth(72),
                                            height: normalizeHeight(24)
                                        )
                                        .foregroundStyle(.colorSurfaceDark)

                                    Text(i == 0 ? "All" : games[i - 1].name)
                                        .font(
                                            .dmSans(
                                                normalize(12),
                                                weight: selectedSearchIndex == i
                                                    ? .bold : .regular
                                            )
                                        )
                                        .foregroundStyle(.colorTextDark)
                                        .lineLimit(1)
                                }
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }

            // MARK: - Fixed Buttons (Search Toggle & Sort)
            // These stay visible and fixed on the right side

            if !showSearch {
                // Search Toggle Button
                Button {
                    withAnimation {
                        showSearch = true
                        isFocused = true
                    }
                } label: {
                    Image("MagnifyingGlass")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(22),
                            height: normalizeWidth(22)
                        )
                        .foregroundStyle(.colorTextDark)
                        .padding(.leading, normalizeWidth(2))
                }
            }

            // Sort Button
            Button {
                if sort == "asc" {
                    sort = "desc"
                } else {
                    sort = "asc"
                }
            } label: {
                Image(sort == "asc" ? "ArrowsDownUp" : "ArrowsDownUp2")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(24),
                        height: normalizeWidth(24)
                    )
                    .foregroundStyle(.colorTextDark)
                    .padding(.leading, normalizeWidth(6))
            }
        }
    }
}
