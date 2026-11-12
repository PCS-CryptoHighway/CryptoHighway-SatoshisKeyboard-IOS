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
    @State private var showMemberSignOutConfirm = false
    var body: some View {
        VStack(spacing: 0){

            // A · SONUÇLU — oturum kapanıyor. Köprü tıkırtısı DEĞİL.
            Button {
                SFXManager.shared.playEnhanced(.action, haptic: .medium)
                //MARK: Logout
                // MİSAFİR S7 — anonim oturumda çıkış onay ister: ilerleme bu
                // cihaza/oturuma bağlı; sessiz kayıp sürpriz olur.
                if Auth.auth().currentUser?.isAnonymous == true {
                    showGuestSignOutConfirm = true
                    return
                }
                // 🔴 KAYITLI OYUNCU DA ONAY GÖRÜR (2026-08-22).
                // Onay YALNIZ misafir dalında vardı; kayıtlı oyuncu tek dokunuşla
                // oturumdan düşüyordu ([[feedback-ikiz-ekran]]: tek yerde kapatılan
                // kusur ikizinde yaşar — burada ikiz başka ekran değil, AYNI butonun
                // öbür kolu).
                //
                // ⚠ GEREKÇE GERİ-DÖNÜŞSÜZLÜK DEĞİL. Misafirin metni
                // (`guest.signout.body`) *"there is no way back in"* diyor ve bu
                // kayıtlı oyuncu için YANLIŞ olur — e-posta/Apple/Google ile geri
                // girer. Onayın sebebi YANLIŞ DOKUNUŞ: bu sheet 180pt ve "Logout"
                // ile "Delete Account" 16pt aralıkla yan yana duruyor.
                showMemberSignOutConfirm = true
            } label: {
                Text("Logout")
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.vertical, normalizeHeight(16))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .frame(width: normalizeWidth(350))
                            .foregroundStyle(Color.rdlGirdi)
                    )
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(48))
            }
            .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
            
            // A · GERİ ALINAMAZ — bu ekranın en ağır dokunuşu.
            // `.warning` haptiği bilerek: silme, gezinmeyle aynı hissi taşıyamaz.
            Button {
                SFXManager.shared.playEnhanced(.action, haptic: .warning)
                //MARK: Logout
                deleteAccount()
            } label: {
                Text(AppLocale.t("account.delete.title"))
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlZararCH)
                    .padding(.vertical, normalizeHeight(16))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .frame(width: normalizeWidth(350))
                            .foregroundStyle(Color.rdlZararCH.opacity(0.3))
                    )
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))
            }
            .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(
            Color.rdlGirdi
        )
        .presentationDetents([.height(normalizeHeight(180))])
        .presentationDragIndicator(.visible)
        .confirmationDialog(
            Text(LocalizedStringKey("guest.signout.title")),
            isPresented: $showGuestSignOutConfirm,
            titleVisibility: .visible
        ) {
            // his:[YOK] — sistem `confirmationDialog`u kendi töreni: açılışı ve
            // kapanışı platformun; üçüncü bir işaret gürültüdür.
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
        // Kayıtlı oyuncunun onayı — misafirinkiyle AYNI iskelet, İKİ buton.
        // `guest.signout.linkFirst` BURAYA KONMAZ: kayıtlı oyuncunun bağlayacağı
        // bir kayıt yok, o seçenek yalnız misafir dalının anlamını taşır.
        .confirmationDialog(
            Text(LocalizedStringKey("account.signout.title")),
            isPresented: $showMemberSignOutConfirm,
            titleVisibility: .visible
        ) {
            Button(role: .destructive) {
                // Sıra misafir dalıyla AYNI: önce sheet kapanır, sonra oturum.
                dismiss()
                SessionManager.shared.signOut()
            } label: {
                Text(LocalizedStringKey("account.signout.confirm"))
            }
            Button(AppLocale.t("common.cancel"), role: .cancel) {}
        } message: {
            Text(LocalizedStringKey("account.signout.body"))
        }
    }
}

#Preview {
    @Previewable @State var showSheet = true
    ZStack{
        Color.rdlZemin
            .ignoresSafeArea()
    }
    .sheet(isPresented: $showSheet) {
        SwitchAccountSheet()
    }
}
