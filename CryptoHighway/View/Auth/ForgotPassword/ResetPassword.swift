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
    @State private var confirmError: Bool = false
    @State private var showSuccessSheet: Bool = false
    
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack(spacing: 0){
                    
                    ArrowLeft {
                        dismiss()
                    }
                    
                    HStack{
                        Text("Reset Password")
                            .font(.dmSans( normalize(24), weight: .bold))
                            .foregroundColor(.colorTextDark)
                        Spacer()
                    }
                    .padding(.top, normalizeHeight(36))
                    
                    HStack{
                        Text("Your new password must be different from previous used password.")
                            .font(.system(size: normalize(14), weight: .regular))
                            .foregroundStyle(.colorTextDark)
                        Spacer()
                    }
                    .padding(.top, normalizeHeight(13))
                    
                    CustomPasswordInput(password: $password, placeholder: "New Password", leftIconName: "LockKey", error: error)
                        .padding(.top, normalizeHeight(47))
                    
                    CustomPasswordInput(password: $confirmPassword, placeholder: "Confirm New Password", leftIconName: "LockKey", error: confirmError)
                        .padding(.top, normalizeHeight(16))
                    
                    Text("Use 8 or more characters with a mix of letters, numbers, and symbols.")
                        .font(.dmSans(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                        .padding(.top, normalizeHeight(18))
                    
                    CustomButton(title: "Reset Password") {
                        vm.resetPassword(password: password, email: router.forgotEmail, resetToken: router.resetToken) {
                            showSuccessSheet = true
                        }
                    }
                    .padding(.top, normalizeHeight(32))
                    
                    FooterButton(firstText: "Already have an account?", secondText: "Sign In") {
                        router.pushSignIn()
                    }
                    .padding(.top, normalizeHeight(260))
                }
                .padding(.horizontal, normalizeWidth(16))
            }
            .onTapGesture {
                hideKeyboard()
            }
            .sheet(isPresented: $showSuccessSheet, onDismiss: {
                showSuccessSheet = false
                router.returnToSignIn()
            }) {
                CustomSheetView(imageName: "passwordChanged", firstText: "Password Changed", secondText: "Your password has been changed successfully", imageHeight: 190, imageWidth: 145) {
                    showSuccessSheet = false
                }
            }
       
        }
    }
}

#Preview {
    ResetPassword()
}
