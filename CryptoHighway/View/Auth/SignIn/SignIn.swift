//
//  SignIn.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct SignIn: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @StateObject private var vm = AuthViewModel()
    @StateObject private var signInVM = SignInViewModel()

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorBackgroundDark
                    .ignoresSafeArea()

                VStack(spacing: 0) {

                    titleSection

                    inputSection

                    forgotPasswordSection

                    signInButtonSection

                    googleAndAppleSection

                    footerSection

                }
                .padding(.horizontal, normalizeWidth(20))

            }
            .onTapGesture {
                hideKeyboard()
            }

        }
        .ignoresSafeArea(.keyboard)
        .onChange(of: vm.errorMessage) { _, newValue in
            if newValue != nil {
                signInVM.showAlert = true
            }
        }
        .alert("Login Failed", isPresented: $signInVM.showAlert) {
            Button("OK", role: .cancel) {
                vm.errorMessage = nil
                signInVM.showAlert = false
            }
        } message: {
            Text(vm.errorMessage ?? "Unknown error")
        }
    }

    private func trySignIn() {
        vm.signIn {
            // Sign in başarılı, şimdi email verification durumunu kontrol et
            let email = vm.email.lowercased()

            if SessionManager.shared.isEmailVerified(for: email) {
                // Email doğrulanmış, ana uygulamaya geç
                router.onSignedIn()
            } else {
                // Email doğrulanmamış, verify ekranına yönlendir
                router.verifyEmail = email
                router.createEmail = email
                router.pushVerifyEmail()
            }
        }
    }
}

extension SignIn {

    @ViewBuilder
    private var titleSection: some View {
        CryptoHighwayHeader()

        Text(LocalizedStringKey(signInVM.signIn))
            .font(.dmSans(30, weight: .bold))
            .foregroundStyle(.colorTextDark)
            .padding(.top, normalizeHeight(51))
    }

    @ViewBuilder
    private var inputSection: some View {
        CustomTextInput(
            input: $vm.email,
            placeholder: signInVM.emailPlaceholder,
            iconName: "email",
            error: signInVM.showAlert
        )
        .padding(.top, normalizeHeight(87))

        CustomPasswordInput(
            password: $vm.password,
            error: signInVM.showAlert
        )
        .padding(.top, normalizeHeight(16))
    }

    @ViewBuilder
    private var forgotPasswordSection: some View {
        HStack {
            Button {
                signInVM.authRememberMe.toggle()
            } label: {
                Image(
                    !signInVM.authRememberMe
                        ? "checkSquare" : "checkSquareFill"
                )
                .renderingMode(.template)
                .resizable()
                .frame(
                    width: normalizeWidth(20),
                    height: normalizeHeight(20)
                )
                .foregroundStyle(
                    !signInVM.authRememberMe
                        ? .colorTextDark : .colorPrimary1
                )
                Text(LocalizedStringKey(signInVM.rememberMe))
                    .font(.dmSans(12, weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .padding(.leading, normalizeWidth(2))
            }

            Spacer()

            Button {
                //MARK: Forgot Password
                router.confirmType = "reset-password"
                router.pushForgotPassword()
            } label: {
                Text(LocalizedStringKey(signInVM.forgotPassword))
                    .font(.dmSans(12, weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .underline()
            }
        }
        .padding(.top, normalizeHeight(4))
    }

    @ViewBuilder
    private var signInButtonSection: some View {
        if vm.isLoading {
            ProgressView()
                .tint(.colorTextDark)
                .frame(width: normalizeWidth(350), height: normalizeHeight(60))
                .padding(.top, normalizeHeight(42))
        }else{
            CustomButton(title: signInVM.signIn) {
                //MARK: Sign In Button
                trySignIn()
            }
            .padding(.top, normalizeHeight(42))
        }

        orText()
            .padding(.top, normalizeHeight(36))
    }

    @ViewBuilder
    private var googleAndAppleSection: some View {
        VStack(spacing: normalizeHeight(16)) {
            SignInWithButton(
                iconName: "google",
                title: "Sign In With Google"
            ) {
                //MARK: Sign In With Google
                Task {
                    let success = await vm.signInWithGoogle()
                    if success {
                        vm.getAuthUser {
                            router.onSignedIn()
                        } onError: { _ in
                            if let email = FirebaseAuthService
                                .shared.currentUser?.email
                            {
                                SessionManager.shared
                                    .markEmailAsVerified(
                                        email: email
                                    )
                                router.createEmail = email
                                router.createName =
                                    FirebaseAuthService.shared
                                    .currentUser?.displayName ?? ""
                            }
                            router.pushStoryPages()
                        }
                    }
                }
            }

            SignInWithButton(
                iconName: "apple-dark",
                title: "Sign In With Apple"
            ) {
                Task {
                    let success = await vm.signInWithApple()
                    if success {
                        vm.getAuthUser {
                            router.onSignedIn()
                        } onError: { _ in
                            if let email = FirebaseAuthService.shared.currentUser?.email {
                                SessionManager.shared.markEmailAsVerified(email: email)
                                router.createEmail = email
                            }
                            router.createName = FirebaseAuthService.shared.currentUser?.displayName ?? ""
                            router.pushStoryPages()
                        }
                    }
                }
            }
        }
        .padding(.top, normalizeHeight(38))
    }

    @ViewBuilder
    private var footerSection: some View {
        FooterButton(
            firstText: "Don't you have an account?",
            secondText: "Sign Up",
            action: {
                router.pushCreateAccount()
            }
        )
        .padding(.top, normalizeHeight(36))
        .padding(.bottom, normalizeHeight(8))
    }
}

#Preview {
    SignIn()
}
