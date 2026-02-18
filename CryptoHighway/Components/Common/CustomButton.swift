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
    var cornerRadius: CGFloat = 12
    var action: () -> Void = {}
    var body: some View {
        Button {
            hapticFeedback()
            action()
        } label: {

            Text(LocalizedStringKey(title))
                .font(.inter(normalize(16), weight: .semibold))
                .foregroundStyle(textColor)
                .padding(.vertical, normalizeHeight(16))
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: normalize(cornerRadius))
                        .foregroundStyle(bgColor)
                )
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
            ZStack {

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
    ZStack {
        Color.colorTabBar
            .ignoresSafeArea()
        VStack {
            CustomButton()
            CustomBorderButton()
        }
    }
}
