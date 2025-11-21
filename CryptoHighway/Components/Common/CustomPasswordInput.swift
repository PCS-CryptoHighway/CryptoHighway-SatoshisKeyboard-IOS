//
//  CustomPasswordInput.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct CustomPasswordInput: View {
    @Binding var password: String
    @FocusState private var isFocused: Bool
    var placeholder: String = "Password"
    var leftIconName: String = "LockKey"
    var error: Bool = false

    @State private var isSecure: Bool = true

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: normalize(8))
                .stroke(error ? Color.colorError : (!isFocused ? Color.colorTextMutedDark : Color.colorPrimary1), lineWidth: 1)
                .frame(height: normalizeHeight(60))

            HStack(spacing: normalizeWidth(8)) {
                // Left icon
                Image(leftIconName)
                    .renderingMode(.template)
                    .resizable()
                    .frame(
                        width: normalizeWidth(24),
                        height: normalizeHeight(24)
                    )
                    .foregroundStyle(.colorTextMutedDark)

                // Text/Secure field
                Group {
                    if isSecure {
                        SecureField(
                            "",
                            text: $password,
                            prompt: Text(LocalizedStringKey(placeholder))
                                .foregroundStyle(.colorTextMutedDark)
                        )
                        .focused($isFocused)
                    } else {
                        TextField(
                            "",
                            text: $password,
                            prompt: Text(LocalizedStringKey(placeholder))
                                .foregroundStyle(.colorTextMutedDark)
                        )
                        .focused($isFocused)
                    }
                }
                .font(.dmSans(16, weight: .regular))
                .foregroundStyle(.colorTextDark)
                .padding(.leading, normalizeWidth(4))

                Spacer(minLength: 0)

                // Right eye toggle
                Button {
                    isSecure.toggle()
                } label: {
                    Image(isSecure ? "Eye" : "EyeSlash")
                        .renderingMode(.template)
                        .resizable()
                        .frame(
                            width: normalizeWidth(24),
                            height: normalizeHeight(24)
                        )
                        .foregroundStyle(.colorTextMutedDark)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.leading, normalizeWidth(8))
            }
            .padding(.horizontal, normalizeWidth(12))
        }
    }
}
