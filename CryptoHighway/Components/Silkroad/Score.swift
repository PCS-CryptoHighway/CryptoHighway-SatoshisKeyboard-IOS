//
//  Score.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct Score: View {
    var iconName: String
    var iconSize: CGFloat
    var number: String
    var color: Color? = Color.rdlSolukIkincil
    var textColor: Color? = Color.rdlMetin
    var body: some View {
        ZStack{
            RoundedRectangle(cornerRadius: normalize(4))
                .frame(width: normalizeWidth(52), height: normalizeHeight(24))
                .foregroundStyle(Color.rdlGirdi)
            
            HStack{
                Image(iconName)
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(iconSize), height: normalizeHeight(iconSize))
                    .foregroundStyle(color ?? Color.rdlSolukIkincil)
                
                Text(number)
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(textColor ?? Color.rdlMetin)
                    .padding(.trailing, normalizeWidth(4))
                
            }
        }
    }
}

