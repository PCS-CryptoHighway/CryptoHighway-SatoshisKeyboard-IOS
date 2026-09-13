//
//  EditAvatar.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct EditAvatar: View {
    @EnvironmentObject var authVM: AuthViewModel
    var editAction: () -> Void = {}
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Avatar(imageName: authVM.user?.avatarUrl ?? "", frame: 60, showBadge: false)
            
            // B · KÖPRÜ — avatar düzenleme.
            Button {
                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                //MARK: Edit Button
                editAction()
            } label: {
                Image("edit")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(6), height: normalizeWidth(6))
                    .foregroundStyle(.colorSurfaceDark4)
                    .background(
                        Circle()
                            .frame(width: normalizeWidth(12), height: normalizeWidth(12))
                            .foregroundStyle(.colorTextMutedDark2)
                    )
                    .padding(.bottom, normalizeHeight(4))
                    .padding(.trailing, normalizeWidth(4))
            }
            .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
        }
    }
}
