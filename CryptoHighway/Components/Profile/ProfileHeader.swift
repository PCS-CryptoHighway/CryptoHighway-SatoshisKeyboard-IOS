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
    /// X60-550: ekranın ⓘ'si (coachmark tekrar) dişlinin solunda durur;
    /// önce üst şeridin ›'sının üstüne biniyordu.
    var bilgi: AnyView? = nil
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
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .onTapGesture {
                        hapticFeedback()
                        router.pushAccountInfo()
                    }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                
                Spacer()

                if let bilgi { bilgi }

                // B · KÖPRÜ — ayarlara giriş.
                Button {
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    gearButton()
                } label: {
                    Image("GearSix")
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                        .foregroundStyle(Color.rdlMetin)
                        // X60-550: dokunma alanı 24 pt'ydi (HIG alt sınırı
                        // 44). Simge aynı boyda; yalnız vurulabilir alan büyür.
                        .frame(width: RDLOlcu.dokunmaTabani, height: RDLOlcu.dokunmaTabani)
                        .contentShape(Rectangle())
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                .padding(.trailing, -10)   // 44 pt alan simgeyi sağ kenardan içeri itmesin

            }
            .padding(.horizontal, normalizeWidth(16))
            Rectangle()
                .frame(height: normalizeHeight(1))
                .foregroundStyle(Color.rdlCizgiCH)
        }
        .padding(.top, normalizeHeight(12))
    }
}

