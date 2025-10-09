//
//  PositionsCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI

struct PositionsCard: View {
    var body: some View {
        VStack(spacing:0){
            HStack(spacing: normalizeWidth(28)){
                Text("PEPE / USD")
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                
                Text("1000x")
                    .font(.dmSans(normalize(14), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                
                Text("Bull")
                    .font(.dmSans(normalize(14), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                
                Spacer()
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.horizontal, normalizeWidth(10))
            .background(
                RoundedRectangle(cornerRadius: normalize(2))
                    .foregroundStyle(.colorSurfaceDark)
            )
            
            VStack(spacing: normalizeHeight(6)){
                HStack{
                    Text("Size")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                    
                    Spacer()
                    
                    Text("$1.000.000")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }
                
                HStack{
                    Text("Net Value")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                    
                    Spacer()
                    
                    Text("$1.000")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                    
                }
                
                HStack{
                    HStack{
                        Text("PNL")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextDark)
                        
                        Spacer()
                        
                        Text("-$418")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextDark)
                    }
                    
                    Spacer()
                    
                    Text("(-$418)")
                        .font(.dmSans(normalize(8), weight: .medium))
                        .foregroundStyle(.colorError)
                    
                }
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.leading, normalizeWidth(10))
            .padding(.trailing, normalizeWidth(30))
            .background(
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: normalize(2))
                        .foregroundStyle(.colorSurfaceDark3)
                    
                    Rectangle()
                        .fill(Color.colorTextDark)
                        .frame(height: 0.5)
                        .padding(.horizontal, 2)
                }
            )
            
            VStack(spacing: normalizeHeight(6)){
                HStack{
                    Text("Entry Price")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                    
                    Spacer()
                    
                    Text("$118.200,85")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }
                
                HStack{
                    Text("Current Price")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                    
                    Spacer()
                    
                    Text("$118.200,40")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                    
                }
                
                HStack{
                    Text("Liq. Price")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                    
                    Spacer()
                    
                    Text("$118.049,04")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }
                
                HStack{
                    Text("Edit Collateral")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                        .padding(.vertical,normalizeHeight(2))
                        .padding(.horizontal, normalizeWidth(4))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(4))
                                .foregroundStyle(.colorSurfaceDark)
                        )
                    
                    Spacer()
                    
                    Text("TP / SL")
                        .font(.dmSans(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                    
                    Spacer()
                    
                    
                    Text("Close Position")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                        .padding(.vertical,normalizeHeight(2))
                        .padding(.horizontal, normalizeWidth(4))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(4))
                                .foregroundStyle(.colorSurfaceDark)
                        )
                        .padding(.trailing, -normalizeWidth(20))
                    
                }
                .padding(.top, normalizeHeight(10))
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.leading, normalizeWidth(10))
            .padding(.trailing, normalizeWidth(30))
            .background(
                RoundedRectangle(cornerRadius: normalize(2))
                    .foregroundStyle(.colorSurfaceDark3)
            )
            
            
        }
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    PositionsCard()
}
