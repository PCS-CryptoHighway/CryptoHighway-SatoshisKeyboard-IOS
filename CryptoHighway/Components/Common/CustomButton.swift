//
//  CustomButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct CustomButton: View {
    var title: String = "Button"
    var bgColor: Color = .colorSurfaceDark
    var textColor: Color = .colorTextDark
    var action: () -> Void = {}
    var body: some View {
        Button {
            action()
        } label: {
            ZStack{
                RoundedRectangle(cornerRadius: normalize(8))
                    .frame(width: normalizeWidth(350), height: normalizeHeight(60))
                    .foregroundStyle(bgColor)
                
                Text(LocalizedStringKey(title))
                    .font(.dmSans(16, weight: .bold))
                    .foregroundStyle(textColor)
            }
        }
    }
}

#Preview {
    CustomButton()
}
