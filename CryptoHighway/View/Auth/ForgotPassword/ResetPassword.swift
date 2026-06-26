//
//  ResetPassword.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.09.2025.
//

import SwiftUI

struct ResetPassword: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @Environment(\.dismiss) private var dismiss

    @StateObject private var vm = AuthViewModel()

    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var error: Bool = false

    private func validate() {
        // Show error only after user started typing confirmPassword
        if !confirmPassword.isEmpty {
            error = (confirmPassword != password)
        } else {
            error = false
        }
    }

    var isButtonDisabled: Bool {
        // FIX (audit HIGH): min uzunluk politikası yoktu. En az 8 karakter zorunlu.
        error || password.isEmpty || confirmPassword.isEmpty || password.count < 8
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar
                .ignoresSafeArea()

            VStack(spacing: 0) {

                Arrow_Header(title: NSLocalizedString("Set a new password", comment: "")) {
                    router.pop()
                }

                HStack {
                    Text(
                        "Your new password must be different from previous used password."
                    )
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .multilineTextAlignment(.leading)
                    Spacer()
                }
                .padding(.top, normalizeHeight(13))

                CustomPasswordInput(
                    password: $password,
                    placeholder: "New Password",
                    leftIconName: "LockKey",
                    error: error
                )
                .padding(.top, normalizeHeight(28))

                CustomPasswordInput(
                    password: $confirmPassword,
                    placeholder: "Confirm New Password",
                    leftIconName: "LockKey",
                    error: error
                )
                .padding(.top, normalizeHeight(16))
                
                if error {
                    HStack {
                        Text("Passwords do not match")
                            .font(.inter(normalize(12), weight: .regular))
                            .foregroundStyle(.colorError)

                        Spacer()
                    }
                }

                ///öneriler
                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    Text("Suggestions")

                    Text(
                        "1. Mix numbers, texts and symbols in your password."
                    )

                    Text(
                        "2. We recommend that you do not use data such as date of birth, name-surname."
                    )
                }
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, normalizeHeight(16))
                .padding(.horizontal, normalizeWidth(16))
                .background(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(.colorTextDark.opacity(0.02), lineWidth: 2)
                        .foregroundStyle(.clear)
                )
                .padding(.top, normalizeHeight(16))

                Spacer()

            }
            .safeAreaInset(
                edge: .bottom,
                content: {
                    CustomButton(
                        title: "Reset Password",
                        bgColor: isButtonDisabled
                        ? .brand.opacity(0.1)
                        : .brandTunes500,
                        textColor: isButtonDisabled
                            ? .colorTextDark.opacity(0.4)
                        : .brandTunes950
                    ) {
                        vm.resetPassword(
                            password: password,
                            email: router.forgotEmail,
                            resetToken: router.resetToken
                        ) {
                            router.pushResetPasswordSuccess()
                        }
                    }
                    .padding(.bottom, normalizeHeight(16))
                }
            )
            .padding(.horizontal, normalizeWidth(16))
        }
        .onTapGesture {
            hideKeyboard()
        }
        .onChange(of: confirmPassword) { _, _ in
            validate()
        }
    }
}

#Preview {
    ResetPassword()
}
