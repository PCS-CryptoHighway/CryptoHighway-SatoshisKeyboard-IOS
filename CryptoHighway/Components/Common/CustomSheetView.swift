//
//  CustomSheetView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.09.2025.
//

import SwiftUI

struct CustomSheetView: View {

    var imageName: String = ""
    var firstText: String = ""
    var secondText: String = ""
    var imageHeight: CGFloat
    var imageWidth: CGFloat
        var action: () -> Void
    
    var body: some View {
        ZStack {
            Color.colorSurfaceDark
                .ignoresSafeArea()
            VStack{
                HStack{
                    Spacer()
                    Button {
                        action()
                    } label: {
                        Image("XThin")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                            .foregroundStyle(.colorTextDark)
                    }
                }
                .padding(.bottom, normalizeHeight(17))
                Image(imageName)
                    .resizable()
                    .frame(width: normalizeWidth(imageWidth), height: normalizeWidth(imageHeight))
                
                Text(LocalizedStringKey(firstText))
                    .font(.dmSans(normalize(20), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(40))
                
                Text(LocalizedStringKey(secondText))
                    .font(.dmSans(normalize(20), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(40))
                    .multilineTextAlignment(.center)
                
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .presentationDetents([.height(normalizeHeight(510))])
    }
}

