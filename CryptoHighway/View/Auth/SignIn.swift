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
    @State private var authRememberMe: Bool = false
    @State private var showAlert: Bool = false
    
    var navigationTitle: String = "CryptoHighway"
    var emailPlaceholder: String = "Email"
    var rememberMe: String = "Remember Me"
    var forgotPassword: String = "Forgot Password?"
    var signIn: String = "Sign In"
    
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack(spacing: 0){
                    
                    CryptoHighwayHeader()
                    
                    Text(LocalizedStringKey(signIn))
                        .font(.dmSans(30, weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .padding(.top, normalizeHeight(51))
                    
                    CustomTextInput(input: $vm.email, placeholder: emailPlaceholder, iconName: "email", error: showAlert)
                        .padding(.top, normalizeHeight(87))
                    
                    CustomPasswordInput(password: $vm.password, error: showAlert)
                        .padding(.top, normalizeHeight(16))
                    
                    HStack{
                        Button {
                            authRememberMe.toggle()
                        } label: {
                            Image(!authRememberMe ? "checkSquare" : "checkSquareFill")
                                .renderingMode(.template)
                                .resizable()
                                .frame(width: normalizeWidth(20), height: normalizeHeight(20))
                                .foregroundStyle(!authRememberMe ? .colorTextDark : .colorPrimary1)
                            Text(LocalizedStringKey(rememberMe))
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
                            Text(LocalizedStringKey(forgotPassword))
                                .font(.dmSans(12, weight: .regular))
                                .foregroundStyle(.colorTextDark)
                                .underline()
                        }
                    }
                    .padding(.top, normalizeHeight(4))
                    
                    CustomButton(title: signIn){
                        //MARK: Sign In Button
                        trySignIn()
                    }
                    .padding(.top, normalizeHeight(42))
                    
                    orText()
                        .padding(.top, normalizeHeight(36))
                    
                    VStack(spacing: normalizeHeight(16)) {
                        SignInWithButton(iconName: "google", title: "Sign In With Google") {
                            //MARK: Sign In With Google
                            Task {
                                let success = await vm.signInWithGoogle()
                                if success {
                                    vm.getAuthUser { 
                                        router.onSignedIn()
                                    }onError: { _ in
                                        if let email = FirebaseAuthService.shared.currentUser?.email {
                                            SessionManager.shared.markEmailAsVerified(email: email)
                                            router.createEmail = email
                                            router.createName = FirebaseAuthService.shared.currentUser?.displayName ?? ""
                                        }
                                        router.pushStoryPages()
                                    }
                                }
                            }
                        }
                        
                        SignInWithButton(iconName: "apple-dark", title: "Sign In With Apple") {
                            //MARK: Sign In With Google
                        }
                    }
                    .padding(.top, normalizeHeight(38))
                    
                    
                    FooterButton(firstText: "Don't you have an account?", secondText: "Sign Up", action: {
                        router.pushCreateAccount()
                    })
                    .padding(.top, normalizeHeight(36))
                    .padding(.bottom, normalizeHeight(8))
                    
//                    Spacer()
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
                showAlert = true
            }
        }
        .alert("Login Failed", isPresented: $showAlert) {
            Button("OK", role: .cancel) {
                vm.errorMessage = nil
                showAlert = false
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

#Preview {
    SignIn()
}
