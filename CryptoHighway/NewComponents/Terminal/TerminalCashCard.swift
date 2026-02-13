//
//  TerminalCashCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import Kingfisher
import SwiftUI

struct TerminalCashCard: View {
    @EnvironmentObject var userVM: UserViewModel
    @Binding var isBuyMode: Bool
    var pair: PairData?
    var userItem: UserItem?
    var valueText: String
    var estimatedText: String?

    var isLoading: Bool = false

    private var quoteUnit: String {
        guard let pair = pair else { return "USD" }
        if pair.quoteAsset == "USD" {
            return "USD"
        } else {
            return pair.quoteItemName ?? pair.quoteAsset
        }
    }

    var body: some View {
        HStack {
            let imageUrl =
                isBuyMode
                ? (userItem?.imageUrl ?? pair?.baseItemImageUrl ?? "")
                : (userItem?.imageUrl ?? pair?.quoteItemImageUrl ?? "")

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
                .fade(duration: 0.25)
                .cacheOriginalImage()
                .aspectRatio(contentMode: .fill)
                .frame(
                    width: normalizeWidth(32),
                    height: normalizeWidth(32)
                )
                .clipShape(Circle())

            VStack(alignment: .leading) {
                HStack(spacing: 0) {
                    Text(
                        isBuyMode
                            ? (pair?.baseItemName ?? "Select Pair")
                            : (pair?.quoteItemName ?? pair?.quoteAsset
                                ?? "Select Pair")
                    )
                    .font(.inter(13, weight: .semibold))
                    .foregroundStyle(Color(hex: "FFFFFF"))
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
                            ? pair.baseItemName
                            : (pair.quoteItemName ?? pair.quoteAsset)

                        if assetToShow == "USD" {
                            // USD ise Wallet'tan gelen string'i göster
                            Text(
                                formattedPrice(userVM.wallet?.usdBalance ?? "-")
                            )
                            .font(.inter(11, weight: .regular))
                            .foregroundStyle(Color(hex: "FFFFFF"))
                        } else {
                            // Item ise UserItem'dan gelen adedi göster
                            Text("\(userItem?.availableQuantity ?? 0)")
                                .font(.inter(11, weight: .regular))
                                .foregroundStyle(Color(hex: "FFFFFF"))
                        }
                    } else {
                        Text("Select Pair")
                            .font(.inter(11, weight: .regular))
                            .foregroundStyle(Color(hex: "FFFFFF").opacity(0.6))
                    }
                }
            }

            Spacer()

            VStack {
                // Üstte numpadden girilen değer
                Text(valueText)
                    .font(.inter(13, weight: .semibold))
                    .foregroundStyle(Color(hex: "FFFFFF"))

                // Altta market quote'dan gelen estimated total
                if isLoading
                    || (estimatedText != nil && !estimatedText!.isEmpty)
                {
                    let text =
                        (estimatedText == nil || estimatedText!.isEmpty)
                        ? "0000.00 \(quoteUnit)"
                        : "\(formattedPrice(estimatedText))\(quoteUnit)"

                    Text(text)
                        .font(
                            .inter(11, weight: .regular)
                        )
                        .foregroundStyle(
                            Color(hex: "787D8F")
                        )
                        .redacted(reason: isLoading ? .placeholder : [])
                        .shimmering(active: isLoading)
                }
            }
        }
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            ZStack {
                UnevenRoundedRectangle(
                    topLeadingRadius: 12,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: 12
                )
                .fill(Color(hex: "020E14"))
                UnevenRoundedRectangle(
                    topLeadingRadius: 12,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: 12
                )
                .fill(Color(hex: "020E14"))
            }
        )
        .overlay(alignment: .top) {
            Button(action: {
                withAnimation {
                    isBuyMode.toggle()
                }
            }) {
                ZStack {
                    Circle()
                        .foregroundStyle(.colorTabBar)
                        .frame(
                            width: normalizeWidth(44),
                            height: normalizeWidth(44)
                        )

                    Circle()
                        .foregroundStyle(Color(hex: "#FFFFFF").opacity(0.05))
                        .frame(
                            width: normalizeWidth(34),
                            height: normalizeWidth(34)
                        )

                    Circle()
                        .foregroundStyle(Color(hex: "#20FFEA").opacity(0.2))
                        .frame(
                            width: normalizeWidth(32),
                            height: normalizeWidth(32)
                        )

                    Image("ArrowsDownUp2")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(20),
                            height: normalizeWidth(20)
                        )
                        .foregroundStyle(Color(hex: "#20FFEA"))
                }
                .offset(y: -normalizeHeight(25))
            }
        }
    }
}

#Preview {
    NewTerminalView()
        .environmentObject(UserViewModel())
        .environmentObject(RealTimeViewModel())
        .environmentObject(MarketPlaceViewModel())
}
