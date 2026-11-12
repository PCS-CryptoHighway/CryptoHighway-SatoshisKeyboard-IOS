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
                            Text(i == 0 ? AppLocale.t("silkroad.filter.all") : games[i - 1].name)
                                .font(.inter(normalize(12), weight: .medium))
                                .foregroundStyle(
                                    selectedSearchIndex == i
                                        ? Color.rdlVurgu
                                        : Color.rdlMetin.opacity(0.6)
                                )
                                .lineLimit(1)
                                .padding(.vertical, normalizeHeight(8))
                                .padding(.horizontal, normalizeWidth(12))
                                .background(
                                    RoundedRectangle(cornerRadius: normalize(16))
                                        .foregroundStyle(
                                            selectedSearchIndex == i
                                                ? Color.rdlVurgu.opacity(0.2)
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
                    .foregroundStyle(Color.rdlKart)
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
                    .foregroundStyle(showSearch ? Color.rdlVurgu : Color.rdlMetin)
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(
                                showSearch
                                    ? Color.rdlVurgu.opacity(0.2)
                                    : Color.rdlKart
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
                    .foregroundStyle(Color.rdlMetin)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(Color.rdlKart)
                    )
            }
        }
    }
}
