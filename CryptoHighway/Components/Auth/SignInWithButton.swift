//
//  SignInWithButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct SignInWithButton: View {
    var iconName: String = ""
    var title: String = ""
    var action: () -> Void = {}

    var body: some View {
        Button {
            hapticFeedback()
            action()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: normalize(14))
                    .foregroundStyle(.colorTextDark)
                    .frame(height: normalizeHeight(54))

                HStack {
                    Image(iconName)
                        .resizable()
                        .frame(
                            width: normalizeWidth(18),
                            height: normalizeWidth(18)
                        )
                    Text(LocalizedStringKey(title))
                        .fontWeight(.semibold)
                        .font(.system(size: 18))
                        .lineLimit(1)
                        .foregroundStyle(.colorBackgroundDark)
                }
                .padding(.horizontal, normalizeWidth(68))
            }
        }

    }
}

#Preview {
    SignInWithButton()
        .background(Color.black)
}

struct SignInWithCircleButton: View {
    var iconName: String
    var action: () -> Void = {}
    var body: some View {
        Button(
            action: {
                action()
            },
            label: {
                Image(iconName)
                    .resizable()
                    .frame(
                        width: normalizeWidth(20),
                        height: normalizeWidth(20)
                    )
                    .padding(normalize(16))
                    .background(.colorTextDark.opacity(0.05))
                    .clipShape(Circle())
            }
        )
    }
}
