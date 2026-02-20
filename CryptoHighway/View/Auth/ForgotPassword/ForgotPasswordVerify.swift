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

    private let ticker = Timer.publish(every: 1, on: .main, in: .common)
        .autoconnect()

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar
                .ignoresSafeArea()

            VStack {
                buttonContent

                checkEmailContent

                otpInputSection
                
                Spacer()

            }
            .safeAreaInset(edge: .bottom, content: {
                continueButtonContent
                    .padding(.bottom, normalizeHeight(16))
            })
            .padding(.horizontal, normalizeWidth(16))
        }
        .onReceive(ticker) { _ in
            guard !canResend, otpStatus != .success else { return }  // success'ta sayacı durdur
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
        .onReceive(vm.$errorMessage.compactMap { $0 }) { _ in
            withAnimation(.easeIn(duration: 0.2)) {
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

extension ForgotPasswordVerify {
    @ViewBuilder
    private var buttonContent: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image("ArrowLeft")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(24),
                        height: normalizeWidth(24)
                    )
                    .foregroundStyle(.colorTextDark)
            }
            Spacer()
        }
    }

    @ViewBuilder
    private var checkEmailContent: some View {
        HStack {
            Text("Please check your email")
                .font(.dmSans(normalize(24), weight: .bold))
                .foregroundColor(.colorTextDark)
            Spacer()
        }
        .padding(.top, normalizeHeight(36))

        HStack {
            Text("We’ve sent a code to \($router.forgotEmail.wrappedValue)")
                .font(.system(size: normalize(14), weight: .regular))
                .foregroundStyle(.colorTextDark)
            Spacer()
        }
        .padding(.top, normalizeHeight(22))
    }

    @ViewBuilder
    private var otpInputSection: some View {
        OTPInput(code: $code, status: $otpStatus) { _ in

        }
        .padding(.top, normalizeHeight(28))
        .onChange(of: code) { _, newValue in
            if newValue.count == 4 && otpStatus != .success {
                otpStatus = .none
                vm.confirmVerificationCode(
                    code: newValue,
                    type: router.confirmType,
                    email: router.forgotEmail
                )
            }
        }
        
        Group {
            if canResend {
                // Sayaç bitti → "Didn't get a code? Resend"
                HStack(spacing: normalizeWidth(6)) {
                    Text("Didn't get a code?")
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.4))

                    Button(action: resendCode) {
                        Text("Resend")
                            .font(.inter(normalize(13), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                    }
                    .buttonStyle(.plain)
                }
                .transition(.opacity)
            } else {
                // Sayaç çalışıyor → "Send code again" + timer
                HStack(spacing: normalizeWidth(8)) {
                    Text("Send code again")
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .opacity(0.6)

                    Text(timeString(remainingSec))
                        .font(.inter(normalize(13), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                }
                .transition(.opacity)
            }
        }
        .padding(.top, normalizeHeight(16))
        .animation(.easeInOut, value: canResend)
    }

    @ViewBuilder
    private var continueButtonContent: some View {
        let isSuccess = otpStatus == .success
        CustomButton(
            title: "Kodu Doğrula",
            bgColor: isSuccess ? Color(hex: "#00FFE6") : Color(hex: "20FFEA").opacity(0.1),
            textColor: isSuccess ? Color(hex: "#002420") : .colorTextDark.opacity(0.4)
        ) {
            guard isSuccess else { return }
            if let token = vm.resetToken {
                router.resetToken = token
            }
            router.pushResetPassword()
        }
    }
}
