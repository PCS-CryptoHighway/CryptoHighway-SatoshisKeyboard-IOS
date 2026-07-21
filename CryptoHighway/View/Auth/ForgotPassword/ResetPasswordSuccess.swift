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
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))
            VStack(spacing: 0) {
                Arrow_Header(title: "") {
                    router.pop()
                }

                Text("Your Password Has Been\nSuccessfully Changed")
                    .font(.inter(normalize(28), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .multilineTextAlignment(.center)

                Text("Your password has been changed successfully")
                    .font(.inter(normalize(14), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(16))

                Image("reset-success")
                    .resizable()
                    .scaledToFit()
                    .scaleEffect(appeared ? 1.5 : 1.35)
                    .padding(.top, normalizeHeight(108))

                Spacer()
            }
            .onAppear {
                // Başarı ekranı ölü açılmasın — tek-atış imza + hafif pop.
                SFXManager.shared.play(.success, haptic: .light)
                withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) { appeared = true }
            }
            .safeAreaInset(edge: .bottom, content: {
                CustomButton(title: "Sign In Again", bgColor: .brandTunes500, textColor: .brandTunes950) {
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
