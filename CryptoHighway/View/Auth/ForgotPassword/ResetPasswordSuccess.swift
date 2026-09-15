//
//  ResetPasswordSuccess.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 20.02.2026.
//

import SwiftUI

struct ResetPasswordSuccess: View {
    @EnvironmentObject var router: AuthFlowRouter
    @State private var appeared = false
    var body: some View {
        ZStack(alignment: .top) {
            // VİTRİN-6 (2026-08-17) — `worn:` burada HER ZAMAN boş: şifre sıfırlama
            // PRE-AUTH akışıdır, kuşanılmış doktrin okunamaz. Zincirin gökyüzü.
            ThresholdBackdrop()
            VStack(spacing: 0) {
                Arrow_Header(title: "") {
                    router.pop()
                }

                // VİTRİN-6 — zincirin eyebrow grameri (VerifyEmail emsali).
                ThresholdEyebrow(.open)
                    .padding(.bottom, normalizeHeight(6))

                Text(AppLocale.t("auth.resetDone.title"))
                    .font(.inter(normalize(24), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .multilineTextAlignment(.center)

                Text(AppLocale.t("auth.resetDone.body"))
                    .font(.inter(normalize(14), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(16))

                Image("reset-success")
                    .resizable()
                    .scaledToFit()
                    .scaleEffect(appeared ? 1.5 : 1.35)
                    .padding(.top, normalizeHeight(64))

                Spacer()
            }
            .onAppear {
                // Başarı ekranı ölü açılmasın — tek-atış imza + hafif pop.
                SFXManager.shared.play(.success, haptic: .light)
                withAnimation(RDLMotion.honest(.spring(response: 0.5, dampingFraction: 0.75))) { appeared = true }
            }
            .safeAreaInset(edge: .bottom, content: {
                CustomButton(title: AppLocale.t("auth.resetDone.cta"), bgColor: .brandTunes500, textColor: .brandTunes950) {
                    router.returnToSignIn()
                }
                .padding(.bottom, normalizeHeight(16))
            })
            .padding(.horizontal, normalizeWidth(16))
        }
    }
}

#Preview {
    ResetPasswordSuccess()
        .environmentObject(AuthFlowRouter())
}
