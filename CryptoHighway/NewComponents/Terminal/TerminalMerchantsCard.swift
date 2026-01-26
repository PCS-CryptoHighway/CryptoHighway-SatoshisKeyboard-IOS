//
//  TerminalMerchantsCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import Kingfisher
import SwiftUI

struct TerminalMerchantsCard: View {
    @EnvironmentObject var userVM: UserViewModel
    var pair: PairData?
    var userItem: UserItem?
    var isBuyMode: Bool = true
    var action: () -> Void = {}

    private var displayAsset: String? {
        guard let pair = pair else { return nil }
        if isBuyMode {
            // Quote tarafını göster - önce quoteItemName, yoksa quoteAsset
            return pair.quoteItemName ?? pair.quoteAsset
        } else {
            // Base tarafını göster
            return pair.baseItemName
        }
    }

    private var displayImageUrl: String {
        if let pair = pair {
            return isBuyMode
                ? (userItem?.imageUrl ?? pair.quoteItemImageUrl ?? "")
                : (userItem?.imageUrl ?? pair.baseItemImageUrl)
        }
        return ""
    }

    var body: some View {
        Button(action: { action() }) {
            HStack {
                let imageUrl =
                    displayImageUrl
                KFImage(URL(string: imageUrl))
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
                    .frame(
                        width: normalizeWidth(32),
                        height: normalizeWidth(32)
                    )
                    .clipShape(Circle())

                VStack(alignment: .leading) {
                    HStack(spacing: 0) {
                        Text(displayAsset ?? "Select Pair")
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(Color(hex: "FFFFFF"))

                        Image("CaretRight")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(.colorTextMutedDark)
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                    }

                    HStack {
                        Image("Wallet")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(.colorTextMutedDark)
                            .frame(
                                width: normalizeWidth(10),
                                height: normalizeWidth(10)
                            )

                        if let pair = pair {
                            let assetToShow =
                                isBuyMode
                                ? (pair.quoteItemName ?? pair.quoteAsset)
                                : pair.baseItemName

                            if assetToShow == "USD" {
                                // USD ise Wallet'tan gelen string'i göster
                                Text(
                                    formattedPrice(
                                        userVM.wallet?.usdBalance ?? "-"
                                    )
                                )
                                .font(.inter(normalize(11), weight: .regular))
                                .foregroundStyle(Color(hex: "FFFFFF"))
                            } else {
                                // Item ise UserItem'dan gelen adedi göster
                                Text("\(userItem?.availableQuantity ?? 0)")
                                    .font(
                                        .inter(normalize(11), weight: .regular)
                                    )
                                    .foregroundStyle(Color(hex: "FFFFFF"))
                            }
                        } else {
                            Text("Select Pair")
                                .font(.inter(normalize(11), weight: .regular))
                                .foregroundStyle(
                                    Color(hex: "FFFFFF").opacity(0.6)
                                )
                        }
                    }
                }
                Spacer()
            }
            .padding(.vertical, normalizeHeight(12))
            .padding(.horizontal, normalizeHeight(16))
            .background(
                ZStack {
                    UnevenRoundedRectangle(
                        topLeadingRadius: normalize(12),
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: normalize(12)
                    )
                    .fill(Color(hex: "020E14"))

                    UnevenRoundedRectangle(
                        topLeadingRadius: normalize(12),
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: normalize(12)
                    )
                    .stroke(Color(hex: "FFFFFF").opacity(0.05), lineWidth: 0.5)
                }
            )
        }
    }
}
