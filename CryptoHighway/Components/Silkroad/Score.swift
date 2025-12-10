//
//  ScoreHeading.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct Score: View {
    var iconName: String
    var iconSize: CGFloat
    var number: String
    var color: Color? = .colorTextMutedDark2
    var textColor: Color? = .colorTextDark
    var body: some View {
        ZStack{
            RoundedRectangle(cornerRadius: normalize(4))
                .frame(width: normalizeWidth(52), height: normalizeHeight(24))
                .foregroundStyle(.colorSurfaceDark)
            
            HStack{
                Image(iconName)
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(iconSize), height: normalizeHeight(iconSize))
                    .foregroundStyle(color ?? .colorTextMutedDark2)
                
                Text(number)
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(textColor ?? .colorTextDark)
                    .padding(.trailing, normalizeWidth(4))
                
            }
        }
    }
}

