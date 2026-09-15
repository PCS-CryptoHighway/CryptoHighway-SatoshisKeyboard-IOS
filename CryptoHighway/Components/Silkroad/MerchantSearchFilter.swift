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

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {

            // MARK: - Filter Buttons
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: normalizeWidth(0)) {
                    ForEach(0..<(games.count + 1), id: \.self) { i in
                        Button(action: {
                            hapticFeedback()
                            selectedSearchIndex = i
                        }) {
                            Text(i == 0 ? "All" : games[i - 1].name)
                                .font(.inter(normalize(12), weight: .medium))
                                .foregroundStyle(
                                    selectedSearchIndex == i
                                        ? .brand
                                        : .colorTextDark.opacity(0.6)
                                )
                                .lineLimit(1)
                                .padding(.vertical, normalizeHeight(8))
                                .padding(.horizontal, normalizeWidth(12))
                                .background(
                                    RoundedRectangle(cornerRadius: normalize(16))
                                        .foregroundStyle(
                                            selectedSearchIndex == i
                                                ? .brand.opacity(0.2)
                                                : .clear
                                        )
                                )
                        }
                        .buttonStyle(LFAPressStyle())
                    }
                }
                .padding(.vertical, normalizeHeight(2))
                .padding(.horizontal, normalizeWidth(2))
            }
            .clipShape(RoundedRectangle(cornerRadius: normalize(16)))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(.colorBlack.opacity(0.2))
            )

            // MARK: - Search Toggle Button
            // B · SEÇİM — arama alanını açar/kapatır.
            Button {
                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                withAnimation(RDLMotion.honest(.easeInOut(duration: 0.25))) {
                    showSearch.toggle()
                }
            } label: {
                Image("MagnifyingGlass")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )
                    .foregroundStyle(showSearch ? .brand : .colorTextDark)
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(
                                showSearch
                                    ? .brand.opacity(0.2)
                                    : .colorBlack.opacity(0.2)
                            )
                    )
            }

            // MARK: - Sort Button
            // B · SEÇİM — sıralama yönü.
            Button {
                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                if sort == "asc" {
                    sort = "desc"
                } else {
                    sort = "asc"
                }
            } label: {
                Image(sort == "asc" ? "ArrowsDownUp" : "ArrowsDownUp2")
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(.colorTextDark)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(.colorBlack.opacity(0.2))
                    )
            }
        }
    }
}
