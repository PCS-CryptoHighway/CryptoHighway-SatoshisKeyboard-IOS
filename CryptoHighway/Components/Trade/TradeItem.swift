//
//  TradeItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct TradeItem: View {
    var tradeText: String
    var body: some View {
        HStack(alignment: .center){
            Text(tradeText)
                .font(.dmSans(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)
            
            Spacer()
            
            Image("CaretCircleRight")
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                .foregroundStyle(.colorTextDark)
        }
        .padding(.vertical, normalizeHeight(8))
        .padding(.horizontal, normalizeWidth(4))
        .background(
            RoundedRectangle(cornerRadius: normalize(4))
                .foregroundStyle(.colorSurfaceDark2)
                .overlay(alignment: .bottom){
                    RoundedRectangle(cornerRadius: normalize(4))
                        .frame(height: normalizeHeight(1))
                        .foregroundStyle(.colorSurfaceDark4)
                }
        )
        .padding(.horizontal, normalizeWidth(16))
    }
}

