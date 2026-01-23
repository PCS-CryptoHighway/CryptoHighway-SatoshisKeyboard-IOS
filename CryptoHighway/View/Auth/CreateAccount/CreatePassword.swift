//
//  CreatePassword.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.09.2025.
//

import SwiftUI

struct CreatePassword: View {
    
    @EnvironmentObject private var router: AuthFlowRouter
    
    @StateObject private var vm = AuthViewModel()
    
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    
    let createPassword: String = "Create password"
    let passwordPlaceHolder: String = "Password"
    let confirmPasswordPlaceHolder: String = "Confirm Password"
    @State private var error: Bool = false
    @State private var showAlert = false
    @State private var showPrivacySheet: Bool = false
    @State private var showTermsSheet: Bool = false
    
    private func validate() {
        // Show error only after user started typing confirmPassword
        if !confirmPassword.isEmpty {
            error = (confirmPassword != vm.password)
        } else {
            error = false
        }
    }
    
    
    var body: some View {
        ZStack{
            Color.colorTabBar
                .ignoresSafeArea()
            
            VStack(spacing: 0){
                
                CryptoHighwayHeader()
                
                Text(LocalizedStringKey(createPassword))
                    .font(.dmSans(30, weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(51))
                
                CustomPasswordInput(password: $vm.password, placeholder: passwordPlaceHolder, leftIconName: "LockKey", error: error)
                    .padding(.top, normalizeHeight(87))
                
                CustomPasswordInput(password: $confirmPassword, placeholder: confirmPasswordPlaceHolder, leftIconName: "LockKey", error: error)
                    .padding(.top, normalizeHeight(16))
                
                if (error){
                    HStack{
                        Text("Passwords do not match")
                            .font(.dmSans(normalize(12), weight: .regular))
                            .foregroundStyle(.colorError)
                        
                        Spacer()
                    }
                }
                
                CustomButton(title: createPassword) {
                    vm.signUp {
                        router.confirmType = "signup"
                        router.pushVerifyEmail()
                    }
                }
                .disabled(error || vm.password.isEmpty || confirmPassword.isEmpty)
                .opacity(error || vm.password.isEmpty || confirmPassword.isEmpty ? 0.5 : 1)
                .padding(.top, normalizeHeight(24))
                
                HStack(alignment: .top){
                    Image(systemName: "info.circle")
                        .resizable()
                        .frame(width: normalizeWidth(13), height: normalizeWidth(13))
                        .foregroundStyle(.colorTextDark)
                    Text("Use at least 8 characters. A mix of letters and numbers works best")
                        .font(.dmSans(normalize(14), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                }
                .padding(.top, normalizeHeight(22))
                
                TermsAndPrivacyPolicy(termsAction: {showTermsSheet = true}, privacyAction: {showPrivacySheet = true})
                .padding(.top, normalizeHeight(220))
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .task {
            if vm.email.isEmpty {
                vm.email = router.createEmail
            }
        }
        .onTapGesture {
            hideKeyboard()
        }
        .onChange(of: confirmPassword) { _, _ in
            validate()
        }
        .onReceive(vm.$errorMessage) { message in
            if let msg = message{
                print(msg)
            }
        }
        .onChange(of: vm.errorMessage, { _, newValue in
            if newValue != nil {
                showAlert = true
            }
        })
        .sheet(isPresented: $showTermsSheet) {
            TermsOfUseSheet()
        }
        .sheet(isPresented: $showPrivacySheet) {
            PrivacyPolicySheet()
        }
        .alert("Something went wrong", isPresented: $showAlert) {
            Button("OK", role: .cancel) {
                vm.errorMessage = nil
                showAlert = false
            }
        } message: {
            Text(vm.errorMessage ?? "Unknown error")
        }
    }
}

#Preview {
    CreatePassword()
        .environmentObject(AuthFlowRouter())
}
