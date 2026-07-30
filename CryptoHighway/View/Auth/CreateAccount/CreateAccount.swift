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
                // Authenticity D1 (yasa 2) — düz colorTabBar zemin yerine
                // StartView'ın atmosfer dili (startBG + üst/alt gradient perde);
                // kayıt ekranı ilk-60-saniye yüzeyinde jenerik form gibi durmaz.
                Color.colorTabBar
                    .ignoresSafeArea()

                // REGRESYON FIX (build 220) — scaledToFill frame'siz kullanılınca
                // görselin ideal genişliği ZStack'i itiyor ve TÜM içerik sağa
                // taşıyordu (Apple butonu ekran dışı, yazılar kesik). Kural:
                // scaledToFill DAİMA geo-frame + clipped ile kafeslenir.
                Image("startBG")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .overlay(alignment: .top) {
                        LinearGradient(colors: [Color(hex: "#031822"), .clear], startPoint: .bottom, endPoint: .top)
                    }
                    .overlay(alignment: .bottom) {
                        LinearGradient(colors: [Color(hex: "#031822").opacity(0.6), .clear], startPoint: .top, endPoint: .bottom)
                    }
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                VStack(spacing: 0) {
                    Arrow_Header(title: NSLocalizedString("Create a new account", comment: "")){
                        router.pop()
                    }

                    // Authenticity D1 (yasa 2) — RDL mono eyebrow hiyerarşisi
                    // (StartView'ın 'WELCOME TO CRYPTOHIGHWAY' dili).
                    Text("JOIN THE HIGHWAY")
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandCyan.opacity(0.85))
                        .tracking(2.5)
                        .padding(.top, normalizeHeight(16))

                    Text(LocalizedStringKey("Create your CryptoHighway account."))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(6))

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
                                // Authenticity D1 (yasa 3) — OAuth hatası sessizce
                                // yutuluyordu (SignIn'deki audit fix'i buraya taşındı):
                                // mesaj errorMessage'a akar, alert tetiklenir.
                                onError: { message in authVM.errorMessage = message }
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
                                // Authenticity D1 (yasa 3) — OAuth hatası sessizce
                                // yutuluyordu (SignIn'deki audit fix'i buraya taşındı):
                                // mesaj errorMessage'a akar, alert tetiklenir.
                                onError: { message in authVM.errorMessage = message }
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
            // Authenticity D1 (yasa 2) — SignIn'in düzeltilmiş hata sunumu
            // birebir: errorMessage akışı → başlıklı alert, OK temizler.
            .alert(isPresented: Binding<Bool>(
                get: { authVM.errorMessage != nil },
                set: { if !$0 { authVM.errorMessage = nil } }
            )) {
                Alert(
                    title: Text("Sign-Up Failed"),
                    message: Text(authVM.errorMessage ?? "Unknown error"),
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
