//
//  AccountInfoItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.10.2025.
//

import SwiftUI

struct AccountInfoItem: View {
    var imageName: String
    var title: String
    var subtitle: String?
    var buttonImageName: String 
    var body: some View {
        HStack{
            Image(imageName)
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(18), height: normalizeWidth(18))
                .foregroundStyle(.colorTextDark)
            
            Text(LocalizedStringKey(title))
                .font(.dmSans(normalize(16), weight: .regular))
                .foregroundStyle(.colorTextDark)
            
            Spacer()
            
            Text(LocalizedStringKey(subtitle ?? ""))
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextDark)
            
            Button {
                //MARK: Caret Right
            } label: {
                Image(buttonImageName)
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                    .foregroundStyle(.colorTextMutedDark2)
            }
            
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.bottom, normalizeHeight(8))
        .overlay(alignment: .bottom){
            Rectangle()
                .frame(height: 1)
                .foregroundColor(.colorTextMutedDark2)
                .padding(.horizontal, normalizeWidth(16))
        }
    }
}

