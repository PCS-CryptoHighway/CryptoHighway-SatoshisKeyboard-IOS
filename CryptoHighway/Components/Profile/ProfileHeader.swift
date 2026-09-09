//
//  ProfileHeader.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.10.2025.
//

import SwiftUI

struct ProfileHeader: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    var username: String
    var gearButton: () -> Void = {}
    var body: some View {
        VStack {
            HStack {
                Avatar(
                    imageName: authVM.user?.avatarUrl ?? "",
                    frame: 24,
                    showBadge: true
                )
                .onTapGesture {
                    // 🔴 MASKELİYDİ (2026-09-08 ikinci tur): nöbet doğrudan hissi 20 SATIRLIK
                    // PENCEREDE arıyordu ve bu tetik komşusunun hissiyle affediliyordu.
                    // Kapsam tetiğin KENDİ closure'ına bağlanınca göründü — `Header.swift`in
                    // ikizi ([[feedback_ikiz_ekran]]).
                    hapticFeedback()
                    router.pushAccountInfo()
                }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                
                Text(username)
                    .font(.dmSans(normalize(22), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .onTapGesture {
                        hapticFeedback()
                        router.pushAccountInfo()
                    }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                
                Spacer()
                
                // B · KÖPRÜ — ayarlara giriş.
                Button {
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    gearButton()
                } label: {
                    Image("GearSix")
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                        .foregroundStyle(.colorTextDark)
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

            }
            .padding(.horizontal, normalizeWidth(16))
            Rectangle()
                .frame(height: normalizeHeight(1))
                .foregroundStyle(.colorBorder)
        }
        .padding(.top, normalizeHeight(12))
    }
}

