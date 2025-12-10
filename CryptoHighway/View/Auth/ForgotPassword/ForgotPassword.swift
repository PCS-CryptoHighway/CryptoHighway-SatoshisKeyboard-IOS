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
    @State private var showSendCodeMessage: Bool = false
    
    var emailPlaceholder: String = "Email address"
    
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack{
                    ArrowLeft {
                        dismiss()
                    }
                    
                    HStack{
                        Text("Forgot Password?")
                            .font(.dmSans( normalize(24), weight: .bold))
                            .foregroundColor(.colorTextDark)
                        Spacer()
                    }
                    .padding(.top, normalizeHeight(36))
                    
                    HStack{
                        Text("Don’t worry! It happens. Please enter the email associated with your account.")
                            .font(.system(size: normalize(14), weight: .regular))
                            .foregroundStyle(.colorTextDark)
                        Spacer()
                    }
                    .padding(.top, normalizeHeight(22))
                    
                    CustomTextInput(input: $email, placeholder: emailPlaceholder, iconName: "email")
                        .padding(.top, normalizeHeight(40))
                    
                    CustomButton(title: "Send Code", action: {
                        //MARK: Send Code Action
                        vm.sendVerificationCode(email: email){
                            showSendCodeMessage = true
                        }
                    })
                    .padding(.top, normalizeHeight(42))
                    
                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(16))
            }
            .sheet(isPresented: $showSendCodeMessage, onDismiss: {
                showSendCodeMessage = false
                router.forgotEmail = email
                router.pushForgotPasswordVerify()
            }) {
                CustomEmailSheetView(firstText: "Check your email", email: $email) {
                    showSendCodeMessage = false
                    router.forgotEmail = email
                    router.confirmType = "reset-password"
                }
            }

        }
    }
}

#Preview {
    ForgotPassword()
}
