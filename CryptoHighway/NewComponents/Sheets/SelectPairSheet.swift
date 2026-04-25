//
//  SelectPairSheet.swift
//  CryptoHighway
//
//  Plan §28 — Item picker for the Terminal Item-Tab.
//  Source-of-truth: `userVM.userItems` (filtered: itemCode != "GOLD").
//  Every row is selectable — both BUY and SELL modes operate on a UserItem.
//
//  Mode-aware subtitle:
//   - SELL: shows "Owned: X".
//   - BUY:  shows "Owned: X" (server picks cheapest order at buy-time).
//

import Kingfisher
import SwiftUI

struct SelectPairSheet: View {
    var isBuyMode: Bool
    var onSelect: (UserItem) -> Void

    @EnvironmentObject var userVM: UserViewModel
    @State private var searchText: String = ""

    // MARK: - Display row

    fileprivate struct ItemRow: Identifiable, Equatable {
        let id: String          // userItem.id
        let item: UserItem
        var name: String { item.name }
        var imageUrl: String { item.imageUrl }
        var ownedQty: Int { item.availableQuantity }
    }

    /// All user-owned game items (excluding GOLD wallet currency).
    /// Sort: ownedQty desc, then name asc.
    private var allItems: [ItemRow] {
        let base = userVM.userItems
            .filter { $0.itemCode != "GOLD" }
            .map { ItemRow(id: $0.id, item: $0) }

        let filtered = searchText.isEmpty
            ? base
            : base.filter { $0.name.localizedCaseInsensitiveContains(searchText) }

        return filtered.sorted { a, b in
            if a.ownedQty != b.ownedQty { return a.ownedQty > b.ownedQty }
            return a.name.localizedCompare(b.name) == .orderedAscending
        }
    }

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                PairSearchField(searchText: $searchText)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))
                    .padding(.bottom, normalizeHeight(12))

                Rectangle()
                    .frame(height: 0.5)
                    .foregroundStyle(.colorTextDark.opacity(0.08))

                if userVM.isLoading && allItems.isEmpty {
                    ProgressView()
                        .tint(.white)
                        .frame(maxHeight: .infinity)
                } else if allItems.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: normalizeHeight(10)) {
                            ForEach(allItems) { row in
                                Button {
                                    onSelect(row.item)
                                } label: {
                                    ItemRowView(row: row, isBuyMode: isBuyMode)
                                }
                                .buttonStyle(.plain)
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

    private var emptyState: some View {
        VStack(spacing: normalizeHeight(8)) {
            Image(systemName: "tray")
                .font(.system(size: normalize(28), weight: .light))
                .foregroundStyle(.colorTextDark.opacity(0.35))
            Text("No items available")
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.6))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Legacy PairRowItem (kept for Pro tab views — ProSearchView/ProView)
// Pro tab is latent post-launch; not deleted. Used only by Pro listings.

struct PairRowItem: View {
    let pair: PairData

    var body: some View {
        HStack {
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
                .fade(duration: 0.25)
                .cacheOriginalImage()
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

            VStack(alignment: .trailing, spacing: 2) {
                Text(pair.lastPrice ?? "")
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.white)
                Text("\(pair.priceChange24h)%")
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(
                        pair.priceChange24h.contains("-") ? Color.red : Color.green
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

// MARK: - Item Row

private struct ItemRowView: View {
    let row: SelectPairSheet.ItemRow
    let isBuyMode: Bool

    var body: some View {
        HStack(spacing: normalizeWidth(12)) {
            KFImage(URL(string: row.imageUrl))
                .placeholder {
                    Circle()
                        .fill(Color.gray.opacity(0.18))
                        .frame(width: normalizeWidth(36), height: normalizeWidth(36))
                }
                .resizable()
                .fade(duration: 0.25)
                .cacheOriginalImage()
                .aspectRatio(contentMode: .fill)
                .frame(width: normalizeWidth(36), height: normalizeWidth(36))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(row.name)
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text("Owned: \(row.ownedQty)")
                    .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                    .foregroundStyle(Color(hex: "787D8F"))
            }

            Spacer(minLength: 0)

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(row.ownedQty)")
                    .font(.system(size: normalize(14), weight: .bold, design: .monospaced))
                    .foregroundStyle(row.ownedQty > 0 ? .white : Color(hex: "787D8F"))
                Text("OWNED")
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.45))
                    .tracking(1.2)
            }
        }
        .padding(.horizontal, normalize(12))
        .padding(.vertical, normalize(10))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color(hex: "031822"))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(Color.white.opacity(0.05), lineWidth: 0.5)
                )
        )
    }
}
