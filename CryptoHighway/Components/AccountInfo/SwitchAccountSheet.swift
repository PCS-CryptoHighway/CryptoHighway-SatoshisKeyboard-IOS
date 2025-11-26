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
                    .padding(.top, normalizeHeight(45))
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(
            Color.colorSurfaceDark
        )
    }
}

#Preview {
    SwitchAccountSheet()
}
