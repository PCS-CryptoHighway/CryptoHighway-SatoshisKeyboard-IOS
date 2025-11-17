//
//  WalletCoin.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct WalletCoin: View {
    var coinName: String
    var coinValue: String
    var body: some View {
        ZStack{
            Rectangle()
                .frame(width: normalizeWidth(40), height: normalizeHeight(30))
                .foregroundStyle(.colorSurfaceDark)
                .overlay(alignment: .trailing) {
//                    Rectangle()
//                        .frame(width: normalizeWidth(1))
//                        .foregroundStyle(.colorTextMutedDark2)
                }
            VStack{
                Text(coinName)
                    .font(.dmSans(normalize(10), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                Text(coinValue)
                    .font(.dmSans(normalize(10), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                
            }
        }
    }
}

