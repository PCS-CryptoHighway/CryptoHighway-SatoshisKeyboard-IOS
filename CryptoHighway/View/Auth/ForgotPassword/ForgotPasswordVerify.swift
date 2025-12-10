//
//  ForgotPasswordVerify.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.09.2025.
//

import SwiftUI

struct ForgotPasswordVerify: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var vm = AuthViewModel()
    
    @State private var remainingSec: Int = 60
    @State private var canResend: Bool = false
    @State private var code: String = ""
    @State private var otpStatus: OTPStatus = .none
    
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack{
                    HStack{
                        Button {
                           dismiss()
                        } label: {
                            Image("ArrowLeft")
                                .resizable()
                                .renderingMode(.template)
                                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                                .foregroundStyle(.colorTextDark)
                        }
                        Spacer()
                    }
                    
                    HStack{
                        Text("Please check your email")
                            .font(.dmSans( normalize(24), weight: .bold))
                            .foregroundColor(.colorTextDark)
                        Spacer()
                    }
                    .padding(.top, normalizeHeight(36))
                    
                    HStack{
                        Text("We’ve sent a code to \($router.forgotEmail.wrappedValue)")
                            .font(.system(size: normalize(14), weight: .regular))
                            .foregroundStyle(.colorTextDark)
                        Spacer()
                    }
                    .padding(.top, normalizeHeight(22))
                    
                    OTPInput(code: $code, status: $otpStatus) { _ in
                        
                    }
                    .padding(.top, normalizeHeight(56))
                    .onChange(of: code) { _, newValue in
                        if newValue.count == 4 && otpStatus != .success{
                            otpStatus = .none
                            vm.confirmVerificationCode(code: newValue, type: router.confirmType, email: router.forgotEmail)
                        }
                    }
                    
                    if otpStatus == .success {
                        CustomButton(title: "Continue") {
                            // TODO: hesap oluşturma adımına geç
                            if let token = vm.resetToken {
                                router.resetToken = token
                            }
                            router.pushResetPassword()
                        }
                        .padding(.top, normalizeHeight(70))
                    } else {
                        Group {
                            if canResend {
                                // Sayaç bitti → "Didn't get a code? Resend"
                                HStack(spacing: normalizeWidth(6)) {
                                    Text("Didn't get a code?")
                                        .font(.dmSans(14, weight: .regular))
                                        .foregroundStyle(.colorTextDark)
                                    
                                    Button(action: resendCode) {
                                        Text("Resend")
                                            .font(.dmSans(14, weight: .semibold))
                                            .foregroundStyle(.colorPrimary1)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .transition(.opacity)
                            } else {
                                // Sayaç çalışıyor → "Send code again" + timer
                                HStack(spacing: normalizeWidth(8)) {
                                    Text("Send code again")
                                        .font(.dmSans(14, weight: .semibold))
                                        .foregroundStyle(.colorTextDark)
                                        .opacity(0.6)
                                    
                                    Text(timeString(remainingSec))
                                        .font(.dmSans(14))
                                        .foregroundStyle(.colorTextDark)
                                }
                                .transition(.opacity)
                            }
                        }
                        .padding(.top, normalizeHeight(70))
                        .animation(.easeInOut, value: canResend)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(16))
            }
        }
        .onReceive(ticker) { _ in
            guard !canResend, otpStatus != .success else { return } // success'ta sayacı durdur
            if remainingSec > 1 {
                remainingSec -= 1
            } else {
                remainingSec = 0
                withAnimation { canResend = true }
            }
        }
        .onChange(of: vm.verificationSucceeded) { _, ok in
            if ok {
                otpStatus = .success
            }
        }
        .onReceive(vm.$errorMessage.compactMap{$0}){ _ in
            withAnimation(.easeIn(duration: 0.2)){
                otpStatus = .error
            }
        }
    }
    
    
    
    private func timeString(_ sec: Int) -> String {
        String(format: "%02d:%02d", sec / 60, sec % 60)
    }
    
    private func resendCode() {
        guard canResend, otpStatus != .success else { return }
        // TODO: burada yeniden kod gönderme API çağrını yap
        vm.sendVerificationCode(email: router.forgotEmail)
        withAnimation {
            canResend = false
            remainingSec = 60
            code = ""
            otpStatus = .none
        }
    }

}
