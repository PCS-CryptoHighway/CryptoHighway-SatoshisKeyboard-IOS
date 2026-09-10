//
//  CoinAction.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI

struct CoinAction: View {
    let text: String
    let pnl: String
    var body: some View {
        VStack {
            HStack{
                Text(text)
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.trailing, normalizeWidth(8))
                
                Text(pnl)
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(pnl.hasPrefix("-") ? Color.brandRed : Color.brandGreen)
                    .contentTransition(.numericText())
                    .padding(.vertical, normalizeHeight(2))
                    .padding(.horizontal, normalizeWidth(3))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(4))
                            .foregroundStyle(pnl.hasPrefix("-") ? Color.brandRed.opacity(0.15) : Color.brandGreen.opacity(0.15))
                    )
                
                Spacer()
                
                LivePriceText(symbol: text, font: .inter(normalize(16), weight: .regular))
                
            }
        }
    }
}
