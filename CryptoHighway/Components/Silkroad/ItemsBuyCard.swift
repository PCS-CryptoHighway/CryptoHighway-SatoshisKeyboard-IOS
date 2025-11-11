//
//  ItemsBuyCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 11.09.2025.
//

import SwiftUI

struct ItemsBuyCard: View {
    let item: CaravanItem
    var body: some View {
        ZStack{
            RoundedRectangle(cornerRadius: normalize(4))
                .frame(width: normalizeWidth(86), height: normalizeHeight(118))
                .foregroundStyle(LinearGradient(colors: [Color(hex: "#464646"), Color(hex: "#343232")], startPoint: .top, endPoint: .bottom))
        
            VStack(spacing: 0){
                HStack{
                    Spacer()
                    Text("00:00")
                        .font(.dmSans(normalize(6), weight: .semibold))
                        .foregroundStyle(.colorTextMutedDark2)
                        .padding(.bottom, normalizeHeight(4))
                        .padding(.trailing, normalizeWidth(2))
                }
                ZStack {
                    Image("arrow2")
                        .resizable()
                        .opacity(0.5)
                        .frame(width: normalizeWidth(20), height: normalizeWidth(20))
                        .padding(.top, normalizeHeight(3))
                        .padding(.horizontal, normalizeWidth(11))
                    
                    Text(item.name)
                        .font(.dmSans(normalize(10), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }
                .padding(normalize(8))
                .background(
                    RoundedRectangle(cornerRadius: normalize(4))
                        .foregroundStyle(.colorSurfaceDark)
                )
                .padding(.top, normalizeHeight(4))
              
                
                Text("\(item.defaultPrice) " + "\(item.defaultPriceCurrency)")
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(11))
                
                Button {
                    print(item.imageUrl)
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: normalize(4))
                            .frame(width: normalizeWidth(40), height: normalizeHeight(16))
                            .foregroundStyle(.colorSurfaceDark)
                        
                        Text("BUY")
                            .font(.dmSans(normalize(10), weight: .bold))
                            .foregroundStyle(LinearGradient(colors: [Color(hex: "#1A7142"), .colorPrimary1], startPoint: .leading, endPoint: .trailing))
                    }
                    .padding(.top, normalizeHeight(3))
                    
                }
            }
            .frame(width: normalizeWidth(86))
            .padding(.bottom, normalizeHeight(9))
            .padding(.top, normalizeHeight(2))
        }
    }
    
    
}
#Preview {
    let item = CaravanItem(id: "1", startsAt: "13/01/2021", endsAt: "17/01/2021", itemId: "1234", name: "Mock Item", imageUrl: "https://placehold.co/200x200?text=Item+3", defaultPrice: "10", defaultPriceCurrency: "USD", googleProductId: "1234", appleProductId: "1234")
    ItemsBuyCard(item: item )
        .background(
            Color.black.frame(width: 500, height: 500)
        )
}
