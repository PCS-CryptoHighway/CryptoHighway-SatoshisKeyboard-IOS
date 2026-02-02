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
                    .font(.inter(normalize(13), weight: .semibold))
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
                            .font(.inter(normalize(11), weight: .regular))
                            .foregroundStyle(Color(hex: "FFFFFF"))
                        } else {
                            // Item ise UserItem'dan gelen adedi göster
                            Text("\(userItem?.availableQuantity ?? 0)")
                                .font(.inter(normalize(11), weight: .regular))
                                .foregroundStyle(Color(hex: "FFFFFF"))
                        }
                    } else {
                        Text("Select Pair")
                            .font(.inter(normalize(11), weight: .regular))
                            .foregroundStyle(Color(hex: "FFFFFF").opacity(0.6))
                    }
                }
            }

            Spacer()

            VStack {
                // Üstte numpadden girilen değer
                Text(valueText)
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(Color(hex: "FFFFFF"))

                // Altta market quote'dan gelen estimated total
                if let estimatedText, !estimatedText.isEmpty {
                    Text("\(formattedPrice(estimatedText))\(quoteUnit)")
                        .font(
                            .inter(normalize(11), weight: .regular)
                        )
                        .foregroundStyle(Color(hex: "787D8F"))
                }
            }
        }
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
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
                .stroke(
                    Color(hex: "FFFFFF").opacity(0.05),
                    lineWidth: 0.5
                )
            }
        )
        .overlay(alignment: .top) {
            Button(action: {
                withAnimation {
                    isBuyMode.toggle()
                }
            }) {
                ZStack {
                    Image("swapButtonActive")
                        .resizable()
                        .frame(
                            width: normalizeWidth(20),
                            height: normalizeWidth(20)
                        )
                    Image("ArrowsDownUp2")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(20),
                            height: normalizeWidth(20)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    isBuyMode
                                        ? Color(hex: "00E6CF")
                                        : Color(hex: "F7A600"),
                                    Color(hex: "FFFFFF"),
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .offset(y: -normalizeHeight(10))
            }
        }
    }
}
