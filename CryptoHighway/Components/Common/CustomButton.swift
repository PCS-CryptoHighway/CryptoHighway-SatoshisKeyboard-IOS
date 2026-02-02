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

struct CustomBorderButton: View {
    var title: String = "Button"
    var bgColor: Color = .colorSurfaceDark
    var textColor: Color = .colorTextDark
    var height: CGFloat = 10
    var width: CGFloat = 10
    var action: () -> Void = {}
    var body: some View {
        Button {
            action()
        } label: {
            ZStack{
                
                Text(LocalizedStringKey(title))
                    .font(.dmSans(16, weight: .bold))
                    .foregroundStyle(textColor)
                    .padding(.vertical, normalizeHeight(height))
                    .padding(.horizontal, normalizeWidth(width))
                    .background {
                        RoundedRectangle(cornerRadius: normalize(20))
                            .stroke(bgColor, lineWidth: 1)
                            .foregroundStyle(.clear)
                    }
            }
        }
    }

}

#Preview {
    ZStack{
        Color.colorTabBar
            .ignoresSafeArea()
        VStack{
            CustomButton()
            CustomBorderButton()
        }
    }
}
