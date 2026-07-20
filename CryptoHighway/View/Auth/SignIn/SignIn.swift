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
        ZStack {
            Color.colorTabBar
                .ignoresSafeArea()

            VStack(spacing: 0) {

                titleSection

                inputSection

                forgotPasswordSection

                googleAndAppleSection

                signInButtonSection

            }
            .padding(.horizontal, normalizeWidth(20))
            .safeAreaInset(edge: .bottom) {
                footerSection
            }

        }
        .onTapGesture {
            hideKeyboard()
        }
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
                SFXManager.shared.playEnhanced(
                    IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.sting ?? ActionSound.login,
                    haptic: .successPop
                )
                AnalyticsManager.shared.track("login", props: ["method": "password"])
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
        Arrow_Header(title: NSLocalizedString("Sign in to your account", comment: "")) {
            router.pop()
        }

        Text(LocalizedStringKey("Sign in to your CryptoHighway account."))
            .foregroundStyle(.colorTextDark.opacity(0.4))
            .font(.inter(normalize(13), weight: .medium))
            .padding(.top, normalizeHeight(16))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, normalizeWidth(52))
    }

    @ViewBuilder
    private var inputSection: some View {
        CustomTextInput(
            input: $vm.email,
            placeholder: signInVM.emailPlaceholder,
            iconName: "email",
            error: signInVM.showAlert
        )
        .padding(.top, normalizeHeight(32))

        CustomPasswordInput(
            password: $vm.password,
            error: signInVM.showAlert
        )
        .padding(.top, normalizeHeight(16))
    }

    @ViewBuilder
    private var forgotPasswordSection: some View {
        HStack {
            Spacer()

            Button {
                //MARK: Forgot Password
                hapticFeedback()
                router.confirmType = "reset-password"
                router.pushForgotPassword()
            } label: {
                HStack {
                    Image("fish")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .frame(
                            width: normalizeWidth(16),
                            height: normalizeWidth(16)
                        )
                    Text(LocalizedStringKey(signInVM.forgotPassword))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.4))

                }
            }
        }
        .padding(.top, normalizeHeight(8))
    }

    private var isFormValid: Bool {
        !vm.email.trimmingCharacters(in: .whitespaces).isEmpty
            && !vm.password.isEmpty
    }

    @ViewBuilder
    private var signInButtonSection: some View {
        Spacer()
        if vm.isLoading {
            ProgressView()
                .tint(.colorTextDark)
                .frame(width: normalizeWidth(350), height: normalizeHeight(60))
                .padding(.top, normalizeHeight(42))
        } else {
            CustomButton(
                title: signInVM.signIn,
                bgColor: isFormValid
                    ? .brandTunes500
                    : .brand.opacity(0.1),
                textColor: isFormValid
                ? .brandTunes950 : .colorTextDark.opacity(0.4)
            ) {
                //MARK: Sign In Button
                trySignIn()
            }
            .disabled(!isFormValid)
        }

    }

    @ViewBuilder
    private var googleAndAppleSection: some View {
        VStack(spacing: normalizeHeight(16)) {
            orText()

            HStack {

                SignInWithCircleButton(
                    iconName: "google",
                    action: {
                        vm.handleGoogleSignIn(
                            onSuccess: {
                                SFXManager.shared.playEnhanced(
                    IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.sting ?? ActionSound.login,
                    haptic: .successPop
                )
                                AnalyticsManager.shared.track("login", props: ["method": "oauth"])
                                router.onSignedIn()
                            },
                            onNewUser: { email, name in
                                router.createEmail = email
                                router.createName = name
                                router.isOAuthFlow = true
                                router.pushCreateUsername()
                            },
                            // FIX (audit MEDIUM): OAuth hatası sessizce yutuluyordu →
                            // mesajı vm.errorMessage'a yaz, mevcut "Login Failed" alert'i tetiklensin.
                            onError: { message in vm.errorMessage = message }
                        )
                    }
                )
                .disabled(vm.isLoading)

                SignInWithCircleButton(
                    iconName: "apple-light",
                    action: {
                        vm.handleAppleSignIn(
                            onSuccess: {
                                SFXManager.shared.playEnhanced(
                    IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.sting ?? ActionSound.login,
                    haptic: .successPop
                )
                                AnalyticsManager.shared.track("login", props: ["method": "oauth"])
                                router.onSignedIn()
                            },
                            onNewUser: { email, name in
                                router.createEmail = email
                                router.createName = name
                                router.isOAuthFlow = true
                                router.pushCreateUsername()
                            },
                            // FIX (audit MEDIUM): OAuth hatası sessizce yutuluyordu →
                            // mesajı vm.errorMessage'a yaz, mevcut "Login Failed" alert'i tetiklensin.
                            onError: { message in vm.errorMessage = message }
                        )
                    }
                )
                .disabled(vm.isLoading)
            }
        }
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(20))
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
        .padding(.top, normalizeHeight(12))
        .padding(.bottom, normalizeHeight(8))
    }
}

#Preview {
    SignIn()
}
