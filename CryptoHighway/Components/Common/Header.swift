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
                    .font(.dmSans(normalize(22), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .onTapGesture {
                        withAnimation(
                            .spring(response: 0.4, dampingFraction: 0.8)
                        ) {
                            openSidebar()
                        }
                    }
                Spacer()

                Avatar(
                    imageName: authVM.user?.avatarUrl ?? "human_1",
                    frame: 24,
                    showBadge: true
                )
                .onTapGesture {
                    avatarTapGesture()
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
