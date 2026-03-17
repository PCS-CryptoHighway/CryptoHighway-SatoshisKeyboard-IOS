//
//  Coins.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI
import Kingfisher

struct Coins: View {
    @Binding var selectedCoin: String

    private let coins = ["SOL", "ETH", "BTC"]

    var body: some View {
        HStack {
            ForEach(coins, id: \.self) { coin in
                Button {
                    selectedCoin = coin
                } label: {
                    let isSelected = selectedCoin == coin
                    HStack(spacing: normalizeWidth(6)) {
                        CoinIconView(symbol: coin, size: normalizeWidth(20))
                        Text(coin)
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(
                                isSelected ? .brand : .colorTextDark.opacity(0.3)
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(24))
                            .fill(
                                isSelected
                                    ? .brand.opacity(0.1)
                                    : .colorTextDark.opacity(0.05)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(24))
                                    .stroke(
                                        isSelected ? .brand.opacity(0.2) : .clear,
                                        lineWidth: 1
                                    )
                            )
                    )
                }
            }
        }
    }
}

#Preview {
    ZStack{
        Color.colorTabBar.ignoresSafeArea()
        Coins(selectedCoin: .constant("SOL"))
    }
}
