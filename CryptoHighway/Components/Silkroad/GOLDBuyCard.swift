//
//  PCSBuyCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct GOLDBuyCard: View {
    var goldCount: String
    var goldPrice: String
    var goldCurrency: String
    var body: some View {
        ZStack{
            RoundedRectangle(cornerRadius: normalize(4))
                .frame(width: normalizeWidth(86), height: normalizeHeight(105))
                .foregroundStyle(LinearGradient(colors: [Color(hex: "#464646"), Color(hex: "#343232")], startPoint: .top, endPoint: .bottom))
            
            Image("cryptogamesfill")
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(79), height: normalizeHeight(93))
                .foregroundStyle(.colorSurfaceDark.opacity(0.4))
            
            VStack {
                ZStack {
                    RoundedRectangle(cornerRadius: normalize(4))
                        .frame(width: normalizeWidth(54), height: normalizeHeight(36))
                        .foregroundStyle(.colorBackgroundDark)
                    
                    Text(goldCount)
                        .font(.dmSans(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                    
                }
                .offset(y: normalizeHeight(1))
                
                Text("\(goldPrice) \(goldCurrency)")
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .offset(y: normalizeHeight(2))
                
                Button {
                    //
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: normalize(4))
                            .frame(width: normalizeWidth(40), height: normalizeHeight(16))
                            .foregroundStyle(.colorSurfaceDark)
                        
                        Text("BUY")
                            .font(.dmSans(normalize(10), weight: .bold))
                            .foregroundStyle(LinearGradient(colors: [Color(hex: "#1A7142"), .colorPrimary1], startPoint: .leading, endPoint: .trailing))
                    }
                }
            }
        }
    }
}

#Preview{
    GOLDBuyCard(goldCount: "11", goldPrice: "11", goldCurrency: "USD")
}
