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
                    router.pushAccountInfo()
                }
                
                Text(username)
                    .font(.dmSans(normalize(22), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .onTapGesture {
                        router.pushAccountInfo()
                    }
                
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

            }
            .padding(.horizontal, normalizeWidth(16))
            Rectangle()
                .frame(height: normalizeHeight(1))
                .foregroundStyle(.colorBorder)
        }
        .padding(.top, normalizeHeight(12))
    }
}

