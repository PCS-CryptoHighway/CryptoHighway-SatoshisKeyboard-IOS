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
    @State private var selectedCountryCode: String = "+90"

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
                        .textContentType(.emailAddress)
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
                    .stroke(error ? Color.colorError : (!isFocused ? .clear : Color.colorTextDark), lineWidth: 1)
                    .fill(error ? Color(hex: "#FB2C36").opacity(0.1) :.colorTextDark.opacity(0.05))
            )

        }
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
