//
//  Header.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct Header: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.openSidebar) var openSidebar
    var pageName: String
    var avatarTapGesture: () -> Void = {}
    var body: some View {
        VStack {
            HStack {
                Text(LocalizedStringKey(pageName))
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .onTapGesture {
                        // Çekmece açılışı her ekranda yaşanır; sessiz
                        // olması hatayı EN ÇOK tekrarlanan yere koyar.
                        hapticFeedback()
                        withAnimation(
                            .spring(response: 0.4, dampingFraction: 0.8)
                        ) {
                            openSidebar()
                        }
                    }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                Spacer()

                Avatar(
                    imageName: authVM.user?.avatarUrl ?? "human_1",
                    frame: 24,
                    showBadge: true
                )
                .onTapGesture {
                    hapticFeedback()
                    avatarTapGesture()
                }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
            }
            .padding(.horizontal, normalizeWidth(16))
            Rectangle()
                .frame(height: normalizeHeight(1))
                .foregroundStyle(Color.rdlCizgiCH)
        }
        .padding(.top, normalizeHeight(12))
    }
}
