//
//  ResetPasswordSuccess.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 20.02.2026.
//

import SwiftUI

struct ResetPasswordSuccess: View {
    @EnvironmentObject var router: AuthFlowRouter
    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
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
                    .scaleEffect(1.5)
                    .padding(.top, normalizeHeight(108))
                
                Spacer()
            }
            .safeAreaInset(edge: .bottom, content: {
                CustomButton(title: "Tekrar Giriş Yap", bgColor: Color(hex: "#00FFE6"), textColor: Color(hex: "#002420")) {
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
