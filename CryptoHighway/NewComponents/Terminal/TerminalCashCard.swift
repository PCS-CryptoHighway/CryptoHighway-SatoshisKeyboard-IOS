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
    /// 2026-07-10 BUG FIX — bu kart "Select Pair" gösteriyordu ama HİÇBİR
    /// aksiyona bağlı değildi (kullanıcı 3 build boyunca buna basıp "açılmıyor"
    /// dedi; wired olan yalnız üstteki sticky TerminalMerchantsCard'dı).
    /// Kart gövdesine tap → pair seçim sheet'i. Swap toggle overlay'i üstte
    /// ayrı Button olduğundan önceliğini korur.
    var onSelectPair: (() -> Void)? = nil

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
                    ZStack {
                        Circle()
                            .fill(Color.gray.opacity(0.1))
                            .frame(width: normalizeWidth(32), height: normalizeWidth(32))

                        let isGold = (isBuyMode ? pair?.baseItemName : (pair?.quoteItemName ?? pair?.quoteAsset))?.lowercased() == "gold" || imageUrl.isEmpty
                        if isGold && (isBuyMode ? pair?.baseItemName : (pair?.quoteItemName ?? pair?.quoteAsset))?.lowercased() == "gold" {
                            Image("gold_icon")
                                .resizable()
                                .scaledToFit()
                                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                        } else {
                            Image(systemName: "cube.box.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: normalizeWidth(20), height: normalizeWidth(20))
                                .foregroundStyle(.gray.opacity(0.5))
                        }
                    }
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
                    .foregroundStyle(.colorTextDark)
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
                            Text(
                                formattedPrice(userVM.wallet?.usdBalance ?? "-")
                            )
                            .font(.inter(11, weight: .regular))
                            .foregroundStyle(.colorTextDark)
                        } else {
                            Text("\(userItem?.availableQuantity ?? 0)")
                                .font(.inter(11, weight: .regular))
                                .foregroundStyle(.colorTextDark)
                        }
                    } else {
                        Text("Select Pair")
                            .font(.inter(11, weight: .regular))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                    }
                }
            }

            Spacer()

            VStack {
                Text(valueText)
                    .font(.inter(13, weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                    .contentTransition(.numericText())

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
            RoundedRectangle(cornerRadius: 12)
                .fill(.colorBlack.opacity(0.2))
        )
        .contentShape(Rectangle())
        .onTapGesture {
            onSelectPair?()
        }
        .overlay(alignment: .top) {
            Button(action: {
                hapticFeedback()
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
                        .foregroundStyle(.colorTextDark.opacity(0.05))
                        .frame(
                            width: normalizeWidth(34),
                            height: normalizeWidth(34)
                        )

                    Circle()
                        .foregroundStyle(.brand.opacity(0.2))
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
                        .foregroundStyle(.brand)
                }
                // Coachmark spotlight'ın toggle'ı TAM çerçevelemesi için anchor
                // burada; .offset yerine negatif padding — offset yalnız render
                // kaydırır, GeometryReader/anchor LAYOUT frame'i okur (spotlight
                // yanlış yeri gösterirdi). Negatif top padding aynı görseli
                // layout seviyesinde üretir.
                .coachmarkAnchor("terminal.swap")
                .padding(.top, -normalizeHeight(25))
            }
            .buttonStyle(LFAPressStyle())
        }
    }
}

#Preview {
    NewTerminalView()
        .environmentObject(UserViewModel())
        .environmentObject(RealTimeViewModel())
        .environmentObject(MarketPlaceViewModel())
}
