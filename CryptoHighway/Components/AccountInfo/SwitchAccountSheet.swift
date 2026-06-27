//
//  SwitchAccountSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.10.2025.
//

import SwiftUI

struct SwitchAccountSheet: View {
    @Environment(\.dismiss) private var dismiss
    var deleteAccount: () -> Void = {}
    var body: some View {
        VStack(spacing: 0){

            Button {
                //MARK: Logout
                // FIX (audit LOW): sheet signOut'tan ÖNCE kapatılır (önceden açık kalıp
                // yalnız app-wide nav-reset'e güveniyordu).
                dismiss()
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
            
            Button {
                //MARK: Logout
                deleteAccount()
            } label: {
                Text("Delete Account")
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorError)
                    .padding(.vertical, normalizeHeight(16))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .frame(width: normalizeWidth(350))
                            .foregroundStyle(.colorError.opacity(0.3))
                    )
                    .padding(.horizontal, normalizeHeight(16))
                    .padding(.top, normalizeHeight(16))
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(
            Color.colorSurfaceDark
        )
        .presentationDetents([.height(normalizeHeight(180))])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    @Previewable @State var showSheet = true
    ZStack{
        Color.colorBackgroundDark
            .ignoresSafeArea()
    }
    .sheet(isPresented: $showSheet) {
        SwitchAccountSheet()
    }
}
