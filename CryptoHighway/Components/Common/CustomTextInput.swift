//
//  CustomTextInput.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct CustomTextInput: View {
    @Binding var input: String
    @FocusState private var isFocused: Bool
    var placeholder: String
    var iconName: String
    var error: Bool = false
    // T3(b) — hepsi VARSAYILANLI: mevcut çağrı yerleri (ForgotPassword:44,
    // SignIn:98, CreateUsername:30, CreateAccount:69) kırılmaz. `contentType`
    // varsayılanı bugünkü hardcoded `.emailAddress` davranışıdır.
    var keyboard: UIKeyboardType = .default
    var contentType: UITextContentType? = .emailAddress
    var submit: SubmitLabel = .return
    var onSubmit: (() -> Void)? = nil

    // T3(a) — odak stroke'u jenerik beyaz yerine kuşanılan doktrinin rengi.
    // Yeni kullanıcıda sessizce brandCyan → regresyon yok; error DAİMA kazanır.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var accent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? .brandCyan }

    var body: some View {
        ZStack {

            HStack {
                Image(iconName)
                    .renderingMode(.template)
                    .resizable()
                    .frame(
                        width: normalizeWidth(20),
                        height: normalizeWidth(20)
                    )
                    .foregroundStyle(.colorTextDark.opacity(0.6))

                ZStack(alignment: .leading) {
                    if input.isEmpty {
                        Text(LocalizedStringKey(placeholder))
                            .font(.inter(normalize(16), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.4))
                            .allowsHitTesting(false)
                    }

                    TextField("", text: $input)
                        .textContentType(contentType)
                        .keyboardType(keyboard)
                        .submitLabel(submit)
                        .onSubmit { onSubmit?() }
                        .font(.inter(normalize(16), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                        .focused($isFocused)
                        .textInputAutocapitalization(.never)
                        .id("singleStableTextField")
                }
                .padding(.leading, normalizeWidth(4))

                Spacer()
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
        CustomTextInput(
            input: .constant(""),
            placeholder: "E-Posta adresiniz",
            iconName: "email",
            error: false
        )
        .padding(.horizontal, normalizeWidth(16))
    }

}
