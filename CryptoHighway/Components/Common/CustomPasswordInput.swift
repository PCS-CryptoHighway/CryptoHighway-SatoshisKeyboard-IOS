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

    // T4 — CustomTextInput ile aynı aile: aynı köşe (16), aynı accent stroke.
    // SignIn bu iki alanı üst üste diziyor; 12 vs 16 farkı "iki ayrı aile"
    // sinyali veriyordu.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var accent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? .brandCyan }

    var body: some View {
        ZStack {
            HStack(spacing: normalizeWidth(8)) {
                // Left icon
                Image(leftIconName)
                    .renderingMode(.template)
                    .resizable()
                    .frame(
                        width: normalizeWidth(20),
                        height: normalizeWidth(20)
                    )
                    .foregroundStyle(.colorTextDark.opacity(0.6))

                // Text/Secure field
                Group {
                    if isSecure {
                        SecureField(
                            "",
                            text: $password,
                            prompt: Text(LocalizedStringKey(placeholder))
                                .foregroundStyle(.colorTextDark.opacity(0.4))
                        )
                        .focused($isFocused)
                    } else {
                        TextField(
                            "",
                            text: $password,
                            prompt: Text(LocalizedStringKey(placeholder))
                                .foregroundStyle(.colorTextDark.opacity(0.4))
                        )
                        .focused($isFocused)
                    }
                }
                .font(.inter(normalize(16), weight: .regular))
                .foregroundStyle(.colorTextDark)
                .padding(.leading, normalizeWidth(4))

                Spacer(minLength: 0)

                // Right eye toggle
                Button {
                    // Bir DURUM toggle'ı: şifre görünür oldu mu olmadı mı?
                    // Göz ikonu değişiyor ama parmak hiçbir şey duymuyordu.
                    hapticFeedback()
                    isSecure.toggle()
                } label: {
                    Image(isSecure ? "Eye" : "EyeSlash")
                        .renderingMode(.template)
                        .resizable()
                        .frame(
                            width: normalizeWidth(20),
                            height: normalizeWidth(20)
                        )
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.leading, normalizeWidth(8))
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalizeHeight(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .stroke(error ? Color.colorError : (!isFocused ? .clear : accent),
                            lineWidth: isFocused && !error ? 1.5 : 1)
                    .fill(error ? Color(hex: "#FB2C36").opacity(0.1)
                                : (isFocused ? accent.opacity(0.06) : .colorTextDark.opacity(0.05)))
            )
        }
        .animation(.easeOut(duration: 0.16), value: isFocused)
    }
}

#Preview {
    ZStack{
        Color.colorTabBar.ignoresSafeArea()
        CustomPasswordInput(password: .constant(""), placeholder: "Şifreniz", leftIconName: "password", error: false)
            .padding(.horizontal)
    }
  
}
