//
//  CreateAccount.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct CreateAccount: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @StateObject private var authVM = AuthViewModel()

    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""

    var createNewAccount: String = "Create new account"
    var namePlaceHolder: String = "Name"
    var emailPlaceHolder: String = "Email or phone"
    var createYourAccount: String = "Create Your Account"

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorTabBar
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    CryptoHighwayHeader()

                    Text(LocalizedStringKey(createNewAccount))
                        .font(.dmSans(30, weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .padding(.top, normalizeHeight(51))

                    CustomTextInput(
                        input: $name,
                        placeholder: namePlaceHolder,
                        iconName: "UserCircle"
                    )
                    .padding(.top, normalizeHeight(87))

                    CustomTextInput(
                        input: $email,
                        placeholder: emailPlaceHolder,
                        iconName: "email"
                    )
                    .padding(.top, normalizeHeight(16))

                    CustomButton(title: createYourAccount) {
                        router.verifyEmail = email
                        router.createName = name
                        router.createEmail = email
                        router.pushCreatePassword()
                    }
                    .padding(.top, normalizeHeight(66))
                    .disabled(email.isEmpty || name.isEmpty)
                    .opacity(email.isEmpty || name.isEmpty ? 0.5 : 1)

                    orText()
                        .padding(.top, normalizeHeight(36))

                    AppleAndGoogleSquare(
                        appleAction: {
                            authVM.handleAppleSignIn(
                                onSuccess: { router.onSignedIn() },
                                onNewUser: { email, name in
                                    router.createEmail = email
                                    router.createName = name
                                    router.pushStoryPages()
                                },
                                onError: { _ in }
                            )
                        },
                        googleAction: {
                            authVM.handleGoogleSignIn(
                                onSuccess: { router.onSignedIn() },
                                onNewUser: { email, name in
                                    router.createEmail = email
                                    router.createName = name
                                    router.pushStoryPages()
                                },
                                onError: { _ in }
                            )
                        }
                    )
                    .padding(.top, normalizeHeight(36))

                    FooterButton(
                        firstText: "Already have an account?",
                        secondText: "Sign In",
                        action: {
                            router.pushSignIn()
                        }
                    )
                    .padding(.top, normalizeHeight(120))
                    .padding(.bottom, normalizeHeight(8))

                }
                .padding(.horizontal, normalizeWidth(20))
            }
            .onTapGesture {
                hideKeyboard()
            }
        }
    }
}

#Preview {
    CreateAccount()
}
