//
//  CryptoCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct CryptoCard: View {
    var coinSymbol: String
    var coinName: String
    var coinPrice: String
    var tetherPrice: String
    var PNL: String
    var averagePrice: String
    var earnAction: () -> Void = {}
    var tradeAction: () -> Void = {}
    var body: some View {
        VStack{
            HStack{
                Circle()
                    .frame(width: normalizeWidth(20), height: normalizeWidth(20))
                    .foregroundStyle(.colorTextDark)
                Text(coinSymbol)
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                
                Spacer()
                
                Text(coinPrice)
                    .font(.dmSans(normalize(16), weight: .regular))
                    .foregroundStyle(.colorTextDark)
            }
            .padding(.horizontal, normalizeWidth(26))
            
            HStack{
                Text(coinName)
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark)
                
                Spacer()
                
                Text(tetherPrice)
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark)
            }
            .padding(.leading, normalizeWidth(50))
            .padding(.trailing, normalizeWidth(26))
            
            HStack{
                Text("Today's PNL")
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark)
                
                Spacer()
                
                Text(PNL)
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorError)
            }
            .padding(.leading, normalizeWidth(50))
            .padding(.trailing, normalizeWidth(26))
            .padding(.top, normalizeHeight(12))
            
            HStack{
                Text("Average Price")
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark)
                
                Spacer()
                
                Text(averagePrice)
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark)
            }
            .padding(.leading, normalizeWidth(50))
            .padding(.trailing, normalizeWidth(26))
            
            HStack{
                Spacer()
                
                Button {
                    //Earn Action
                    earnAction()
                } label: {
                    Text("Earn")
                        .font(.dmSans(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.vertical, normalizeHeight(2))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(4))
                                .foregroundStyle(.colorSurfaceDark3)
                        )
                }
                
                Button {
                    //Earn Action
                    tradeAction()
                } label: {
                    Text("Trade")
                        .font(.dmSans(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.vertical, normalizeHeight(2))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(4))
                                .foregroundStyle(.colorSurfaceDark3)
                        )
                }


            }
            .padding(.top, normalizeHeight(12))
            .padding(.trailing, normalizeWidth(26))
        
        }
        .padding(.vertical, normalizeHeight(20))
        .background(
            RoundedRectangle(cornerRadius: normalize(2))
                .foregroundStyle(.colorBackgroundDark)
                .overlay(alignment: .bottom){
                    RoundedRectangle(cornerRadius: normalize(2))
                        .frame(height: normalizeHeight(1))
                        .foregroundStyle(.colorSurfaceDark4)
                        .padding(.horizontal, normalizeWidth(16))
                }
        )
    }
}

#Preview {
    ZStack{
        Color.colorBackgroundDark
            .ignoresSafeArea()
        CryptoCard(coinSymbol: "PCS", coinName: "PCS", coinPrice: "1234", tetherPrice: "1234", PNL: "%45", averagePrice: "1234")
    }
}
