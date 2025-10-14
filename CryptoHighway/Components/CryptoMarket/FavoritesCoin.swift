//
//  FavoritesCoin.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.10.2025.
//

import SwiftUI

struct FavoritesCoin: View {
    @State var isFavorite: Bool = true
    var coinName: String = "100BTC"
    var toCoin: String = "/USDC"
    var vol: String = "Vol 104,08M"
    var multiplier: String = "5x"
    var isTakerFreePromo: Bool = true
    var current: String = "0,00793"
    var pnl: String = "-%2,10"
    var body: some View {
        HStack(alignment: .top){
            Image(isFavorite ? "starfill" : "star")
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                .foregroundStyle(.colorTextMutedDark)
                .onTapGesture {
                    isFavorite.toggle()
                }
            VStack(alignment: .leading, spacing: normalizeHeight(2)){
                (
                    Text(coinName)
                        .font(.dmSans(normalize(14), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                    +
                    Text(toCoin)
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                )
                
                Text(vol)
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark)
            }
            .padding(.leading, normalizeWidth(8))
            
            Text(multiplier)
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextDark)
            
            if isTakerFreePromo{
                Text("Taker free promo")
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorPrimary2)
                    .padding(.vertical, normalizeHeight(2))
                    .padding(.horizontal, normalizeWidth(4))
                    .background(Color.colorPrimary2.opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: normalize(2)))
                    .padding(.leading, normalizeWidth(16))
            }
            
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: normalizeHeight(2)){
                Text(current)
                    .font(.dmSans(normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                
                Text(pnl)
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorError)
            }
        }
    }
}

#Preview {
    FavoritesCoin()
}
