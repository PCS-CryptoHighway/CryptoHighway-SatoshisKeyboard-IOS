//
//  SwitchAccountSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.10.2025.
//

import SwiftUI

struct SwitchAccountSheet: View {
    var body: some View {
        VStack{
            RoundedRectangle(cornerRadius: normalize(100))
                .frame(width: normalizeWidth(40), height: normalizeHeight(3))
                .foregroundStyle(.colorTextMutedDark2)
                .padding(.top, normalizeHeight(7))
            
            HStack{
                Image("UserCircle")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                    .foregroundStyle(.colorTextMutedDark)
                
                Text("Switch Account")
                    .font(.dmSans(normalize(16), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark)
                Spacer()
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(8))
                    .stroke(lineWidth: normalizeWidth(1))
                    .frame(width: normalizeWidth(350))
                    .foregroundStyle(.colorSurfaceDark4)
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(38))
            
            Button {
                //MARK: Logout
                SessionManager.shared.signOut()
            } label: {
                Text("Logout")
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.vertical, normalizeHeight(16))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .frame(width: normalizeWidth(350))
                            .foregroundStyle(.colorSurfaceDark4)
                    )
                    .padding(.horizontal, normalizeHeight(16))
                    .padding(.top, normalizeHeight(38))
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(
            Color.colorSurfaceDark
        )
        .presentationDetents([.height(normalizeHeight(232))])
    }
}

#Preview {
    SwitchAccountSheet()
}
