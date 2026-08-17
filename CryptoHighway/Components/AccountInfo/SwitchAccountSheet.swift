//
//  SwitchAccountSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.10.2025.
//

import FirebaseAuth
import SwiftUI

struct SwitchAccountSheet: View {
    @Environment(\.dismiss) private var dismiss
    var deleteAccount: () -> Void = {}
    // MİSAFİR S7 — "önce bağlan" teklifi (§3.1): misafirde signOut GERİ
    // DÖNÜŞSÜZDÜR (anonim uid'e bir daha girilemez). Onaysız çıkış yasak.
    var linkAccount: () -> Void = {}
    @State private var showGuestSignOutConfirm = false
    var body: some View {
        VStack(spacing: 0){

            Button {
                //MARK: Logout
                // MİSAFİR S7 — anonim oturumda çıkış onay ister: ilerleme bu
                // cihaza/oturuma bağlı; sessiz kayıp sürpriz olur.
                if Auth.auth().currentUser?.isAnonymous == true {
                    showGuestSignOutConfirm = true
                    return
                }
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
                    .padding(.horizontal, normalizeWidth(16))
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
                    .padding(.horizontal, normalizeWidth(16))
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
        .confirmationDialog(
            Text(LocalizedStringKey("guest.signout.title")),
            isPresented: $showGuestSignOutConfirm,
            titleVisibility: .visible
        ) {
            Button {
                linkAccount()
            } label: {
                Text(LocalizedStringKey("guest.signout.linkFirst"))
            }
            Button(role: .destructive) {
                dismiss()
                SessionManager.shared.signOut()
            } label: {
                Text(LocalizedStringKey("guest.signout.anyway"))
            }
            Button(AppLocale.t("common.cancel"), role: .cancel) {}
        } message: {
            Text(LocalizedStringKey("guest.signout.body"))
        }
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
