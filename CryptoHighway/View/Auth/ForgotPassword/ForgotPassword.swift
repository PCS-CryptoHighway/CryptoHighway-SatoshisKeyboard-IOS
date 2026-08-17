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
    // SESSİZ EKRAN (2026-08-05): bu ekranda hata hiçbir yere yazılmıyordu —
    // `vm.errorMessage` doluyor ama dosyada tek bir okuma yoktu. "Send Code"a
    // basan, şifresini unutmuş bir kullanıcı hiçbir şey görmüyordu: alert yok,
    // satır yok, spinner yok, çift-dokunuş kilidi yok. Buton basılıyor, ekran
    // duruyor. Auth ağacının guard grameri (AuthGuardLine) buraya taşındı.
    @State private var faultText: String? = nil

    var emailPlaceholder: String = "Email address"

    var isEmailValid: Bool {
        !email.isEmpty && email.contains("@")
    }

    var body: some View {
        ZStack(alignment: .top) {
            // VİTRİN-6 (2026-08-17) — zincirin TEK GÖKYÜZÜ. Buradaki ekranlar
                // `DoctrineAtmosphere` (DÜNYA atmosferi) kullanıyordu; ama burası
                // PRE-AUTH: kuşanılmış doktrin yok, o yüzden zaten düz düşüyordu.
                // Auth zincirinin kanonik zemini `ThresholdBackdrop`tur.
                ThresholdBackdrop()
                // E-posta taşıması — Login/CreateAccount'ta yazılan buraya gelir;
                // tek seferlik tüketim (oku ve boşalt — prefillSignInEmail deseni).
                .onAppear {
                    if email.isEmpty, !router.prefillForgotPasswordEmail.isEmpty {
                        email = router.prefillForgotPasswordEmail
                        router.prefillForgotPasswordEmail = ""
                    }
                }

            VStack {
                Arrow_Header(title: AppLocale.t("auth.forgot.title")) {
                    router.pop()
                }

                HStack {
                    // VİTRİN-6 — zincirin eyebrow grameri (VerifyEmail emsali).
                    ThresholdEyebrow(.back)
                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))

                HStack {
                    Text(
                        AppLocale.t("auth.forgot.body")
                    )
                    .font(.inter(normalize(13), weight: .medium))
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    Spacer()
                }
                .padding(.top, normalizeHeight(22))

                CustomTextInput(
                    input: $email,
                    placeholder: emailPlaceholder,
                    iconName: "email"
                )
                .padding(.top, normalizeHeight(28))

                // Ya "bakılıyor" ya "sebep" — sessiz no-op yasak.
                Group {
                    if vm.isLoading {
                        AuthGuardLine(.guidance, AppLocale.t("auth.forgot.sending"))
                            .padding(.top, normalizeHeight(12))
                    } else if let faultText {
                        AuthGuardLine(.fault, faultText)
                            .padding(.top, normalizeHeight(12))
                    }
                }
                .animation(.easeOut(duration: 0.18), value: faultText)

                Spacer()
            }
            .safeAreaInset(edge: .bottom, content: {
                CustomButton(
                    title: vm.isLoading ? AppLocale.t("auth.forgot.cta.sending") : AppLocale.t("auth.forgot.cta.send"),
                    bgColor: isEmailValid ? .brandTunes500 : .brand.opacity(0.1),
                    textColor: isEmailValid ? .brandTunes950 : .colorTextDark.opacity(0.4),
                    action: {
                        //MARK: Send Code Action
                        // In-flight kilidi: hızlı çift dokunuş iki doğrulama
                        // e-postası gönderiyordu.
                        guard isEmailValid, !vm.isLoading else { return }
                        faultText = nil
                        // Kimlik burada normalleşir — gönderme ve onaylama
                        // adımlarının farklı yazım kullanması kayıt/kurtarma
                        // kilidi üretiyordu.
                        let normalized = AuthViewModel.normalizedEmail(email)
                        vm.sendVerificationCode(email: normalized) {
                            router.forgotEmail = normalized
                            router.confirmType = "reset-password"
                            router.pushForgotPasswordVerify()
                        }
                    }
                )
                .disabled(!isEmailValid || vm.isLoading)
                .opacity((!isEmailValid || vm.isLoading) ? 0.5 : 1)
                .padding(.bottom, normalizeHeight(16))
            })
            .padding(.horizontal, normalizeWidth(16))
        }
        .onReceive(vm.$errorMessage.compactMap { $0 }) { msg in
            withAnimation(.easeIn(duration: 0.2)) { faultText = msg }
            HapticManager.fire(.warning)
        }
    }
}

#Preview {
    ForgotPassword()
}
