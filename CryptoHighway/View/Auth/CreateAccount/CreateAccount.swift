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

    var createNewAccount: String = "Register"
    var namePlaceHolder: String = "Name"
    var emailPlaceHolder: String = "Email or phone"
    var createYourAccount: String = "Create Your Account"

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorTabBar
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Arrow_Header(title: NSLocalizedString("Create a new account", comment: "")){
                        router.pop()
                    }

                    Text(LocalizedStringKey("Create your CryptoHighway account."))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(16))

                    CustomTextInput(
                        input: $email,
                        placeholder: emailPlaceHolder,
                        iconName: "email"
                    )
                    .padding(.top, normalizeHeight(28))

                    orText()
                        .padding(.top, normalizeHeight(36))
                    
                    HStack(spacing: normalizeWidth(16)){
                        SignInWithCircleButton(iconName: "google") {
                            authVM.handleGoogleSignIn(
                                onSuccess: {
                                    SFXManager.shared.playEnhanced(ActionSound.login, haptic: .successPop)
                                    router.onSignedIn()
                                },
                                onNewUser: { email, name in
                                    router.createEmail = email
                                    router.createName = name
                                    router.isOAuthFlow = true
                                    router.pushCreateUsername()
                                },
                                onError: { _ in }
                            )
                        }
                        SignInWithCircleButton(iconName: "apple-light") {
                            authVM.handleAppleSignIn(
                                onSuccess: {
                                    SFXManager.shared.playEnhanced(.login, haptic: .successPop)
                                    router.onSignedIn()
                                },
                                onNewUser: { email, name in
                                    router.createEmail = email
                                    router.createName = name
                                    router.isOAuthFlow = true
                                    router.pushCreateUsername()
                                },
                                onError: { _ in }
                            )
                        }
                    }
                    .padding(.top, normalizeHeight(36))
                    
                    Spacer()
                    
                    CustomButton(title: createYourAccount, bgColor: email.isEmpty ? .brand.opacity(0.1) : .brandTunes500, textColor: email.isEmpty ? .colorTextDark.opacity(0.4) : .brandTunes950) {
                        router.verifyEmail = email
                        router.createEmail = email
                        authVM.sendVerificationCode(email: router.verifyEmail) {
                            router.pushVerifyEmail()
                        }
                    }
                    .padding(.top, normalizeHeight(66))
                    .disabled(email.isEmpty)
                    .opacity(email.isEmpty ? 0.5 : 1)

                    
                }
                .safeAreaInset(edge: .bottom, content: {
                    FooterButton(
                        firstText: "Already have an account?",
                        secondText: "Sign In",
                        action: {
                            router.pushSignIn()
                        }
                    )
                    .padding(.top, normalizeHeight(12))
                    .padding(.bottom, normalizeHeight(16))
                })
                .padding(.horizontal, normalizeWidth(20))
            }
            .alert(isPresented: Binding<Bool>(
                get: { authVM.errorMessage != nil },
                set: { if !$0 { authVM.errorMessage = nil } }
            )) {
                Alert(
                    title: Text("Error"),
                    message: Text(authVM.errorMessage ?? ""),
                    dismissButton: .default(Text("OK"))
                )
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
