import SwiftUI

struct VerifyEmail: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var vm = AuthViewModel()
    
    
    @State private var code: String = ""
    
    @State private var remainingSec: Int = 60
    @State private var canResend: Bool = false
    @State private var otpStatus: OTPStatus = .none
    
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { _ in
            ZStack {
                DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))
                
                VStack {
                    // Header
                    ZStack {
                        Text("Verify Email")
                            .font(.dmSans(16, weight: .semibold))
                            .foregroundStyle(.colorTextDark)
                        
                        HStack {
                            Button {
                                dismiss()
                            } label: {   
                                Image("ArrowLeft")
                                    .renderingMode(.template)
                                    .resizable()
                                    .frame(width: normalizeWidth(24), height: normalizeHeight(24))
                                    .foregroundStyle(.colorTextDark)
                            }
                            Spacer()
                        }
                    }
                    .padding(.top, normalizeHeight(22))
                    
                    // Info texts
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Enter your verification code")
                                .font(.dmSans(20, weight: .bold))
                                .foregroundStyle(.colorTextDark)
                                .padding(.top, normalizeHeight(40))
                            
                            Text("We've sent a 4-digit code to")
                                .font(.dmSans(14))
                                .foregroundStyle(.colorTextDark)
                                .padding(.top, normalizeHeight(16))

                            // FIX (audit MEDIUM): kod gönderme/doğrulama router.createEmail
                            // kullanıyor (confirm/markVerified/resend); görüntülenen e-posta da
                            // createEmail olmalı (önceden verifyEmail gösterilip tutarsızlık vardı).
                            Text(router.createEmail)
                                .font(.dmSans(14))
                                .foregroundStyle(.colorTextDark)
                            
                            Text("Please check your inbox and enter it below.")
                                .font(.dmSans(14))
                                .foregroundStyle(.colorTextDark)
                        }
                        Spacer()
                    }
                    
                    // OTP input
                    OTPInput(code: $code, status: $otpStatus) { _ in
                        
                    }
                    .padding(.top, normalizeHeight(60))
                    .onChange(of: code) { _, newValue in
                        if newValue.count == 4 && otpStatus != .success {
                            otpStatus = .none
                            vm.confirmVerificationCode(code: newValue, type: "pre-verify", email: router.createEmail)
                        }
                    }
                    
                    // Success → button, else → resend/timer
                    if otpStatus == .success {
                        CustomButton(title: "Create your account", bgColor: .brandTunes500, textColor: .brandTunes950) {
                            router.pushCreateName()
                        }
                        .padding(.top, normalizeHeight(110))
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
                        .padding(.top, normalizeHeight(110))
                        .animation(.easeInOut, value: canResend)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(20))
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
                // Doğrulama başarısı sessiz kalmasın (imza).
                SFXManager.shared.play(.success, haptic: .successPop)
                SessionManager.shared.markEmailAsVerified(email: router.createEmail)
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
        
        // Kodu yeniden gönder
        vm.sendVerificationCode(email: router.createEmail)
        
        // Timer'ı resetle
        withAnimation {
            canResend = false
            remainingSec = 60 // 1 dakika bekleme süresi
            code = "" // Mevcut kodu temizle
            otpStatus = .none // Status'u resetle
        }
    }
}
