//
//  ForgotPassword.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.09.2025.
//

import SwiftUI

struct ForgotPassword: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @Environment(\.dismiss) private var dismiss

    @StateObject private var vm = AuthViewModel()

    @State private var email: String = ""

    var emailPlaceholder: String = "Email address"
    
    var isEmailValid: Bool {
        !email.isEmpty && email.contains("@")
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar
                .ignoresSafeArea()

            VStack {
                Arrow_Header(title: "Forgot Password") {
                    router.pop()
                }

                HStack {
                    Text(
                        "You can reset your CryptoHighway password from this menu. A verification code will be sent to your e-mail address."
                    )
                    .font(.inter(normalize(13), weight: .medium))
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    Spacer()
                }
                .padding(.top, normalizeHeight(22))

                CustomTextInput(
                    input: $email,
                    placeholder: emailPlaceholder,
                    iconName: "email"
                )
                .padding(.top, normalizeHeight(28))

                Spacer()
            }
            .safeAreaInset(edge: .bottom, content: {
                CustomButton(
                    title: "Send Code",
                    bgColor: isEmailValid ? Color(hex: "00FFE6") : Color(hex: "20FFEA").opacity(0.1),
                    textColor: isEmailValid ? Color(hex: "002420") : .colorTextDark.opacity(0.4),
                    action: {
                        //MARK: Send Code Action
                        vm.sendVerificationCode(email: email) {
                            router.forgotEmail = email
                            router.confirmType = "reset-password"
                            router.pushForgotPasswordVerify()
                        }
                    }
                )
                .padding(.bottom, normalizeHeight(16))
            })
            .padding(.horizontal, normalizeWidth(16))
        }
    }
}

#Preview {
    ForgotPassword()
}
