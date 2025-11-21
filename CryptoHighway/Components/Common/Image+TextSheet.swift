//
//  Image+TextSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.10.2025.
//

import SwiftUI

struct Image_TextSheet: View {
    var imageName: String
    var text: String
    var body: some View {
        ZStack{
            Color.colorSurfaceDark
                .ignoresSafeArea()
            VStack{
                Image(imageName)
                    .resizable()
                    .frame(width: normalizeWidth(48), height: normalizeWidth(48))
                    .padding(.top, normalizeHeight(40))
                
                Text(LocalizedStringKey(text))
                    .font(.dmSans(normalize(16), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(12))
                    .multilineTextAlignment(.center)
            }
        }
    }
}

