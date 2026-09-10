//
//  MineRiftSecondPage.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.09.2025.
//

// ─────────────────────────────────────────────────────────────────────────────
// i18n:[ÖLÜ] — 2026-08-16, ÖLÇÜLDÜ (rota taraması, tahmin değil)
//
// Bu yüzeye giden ROTA YOK. `GamesHubView` MINERIFT ve MERGEFALL'ı
// `forgingCard(...)` ile çiziyor (GamesHubView.swift:44-53) — o kart bir
// `Button` DEĞİL, dövülme hâlindeki modülün ilanı. Canlı tek modül DŌJŌ
// (`pushFightArenaGate`). `MainFlowRouter`da `pushMineRift`/`pushMergeFall`
// yok; repo genelinde bu tipe giden tek referans zinciri kendi içinde kapalı.
//
// NE ANLAMA GELİR: buradaki hiçbir dize bir oyuncuya ULAŞMIYOR. Bu yüzden
// `strings_doctor` dil cırcırları (C8-C12) bu dosyayı SAYMAZ — ölü yüzeyin
// çevirisi, sürüme giren `.strings` tablosunu hiç okunmayacak satırlarla
// şişirir ve GERÇEK borcu gizler.
//
// SİLİNMEZ ([[feedback-transform-dont-delete]]): korunan şey render yolu
// değil BİLGİ. Modül gerçekten açılırsa bu mühür kaldırılır ve dosya aynı
// turda dil kapısından geçirilir — mühürün kalkması dilin borcunu da açar.
// ─────────────────────────────────────────────────────────────────────────────
import SwiftUI

struct MineRiftSecondPage: View {
    var selectedBodyImageName: String? = nil
    var selectedAvatarImageName: String? = nil
    var selectedControllerImageName: String? = nil
    var arrowAction: () -> Void = { }
    var onImageTap: () -> Void = { }
    var onAvatarTap: () -> Void = { }
    @State private var imageColored: Bool = false
    @State private var avatarColored: Bool = false
    
    private func toggleCircleExclusive() {
        // Toggle avatar; image is always the opposite
        avatarColored.toggle()
        imageColored = !avatarColored
    }
    
    private func toggleMineriftExclusive() {
        // Toggle image; avatar is always the opposite
        imageColored.toggle()
        avatarColored = !imageColored
    }
    
    var body: some View {
        VStack{
            HStack{
                Button {
                    withAnimation {
                        arrowAction()
                    }
                } label: {
                    Image("ArrowLeft")
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                        .foregroundStyle(.colorTextDark)
                }
                
                Spacer()
            }
            .padding(.top, normalizeHeight(27))
            .padding(.horizontal, normalizeWidth(16))
            HStack(alignment: .top) {
                ZStack(alignment: .top) {
                    Image(selectedBodyImageName ?? (imageColored ? "mineriftcolored" : "minerift"))
                        .resizable()
                        .frame(width: normalizeWidth(221), height: normalizeHeight(280))
                        .onTapGesture {
                            toggleMineriftExclusive()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                                withAnimation {
                                    if (imageColored == true) {
                                        onImageTap()
                                    }else{
                                        onAvatarTap()
                                    }
                                }
                            }
                        }
                        .accessibilityAddTraits(.isButton)   // 15.4 · VoiceOver: bu görsel bir KUMANDA
                        .accessibilityLabel(AppLocale.t("a11y.minerift.chooseBody"))
                    
                    Image(selectedAvatarImageName ?? (avatarColored ? "circlecolored" : "circle"))
                        .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                        .foregroundStyle(.colorSurfaceDark3)
                        .padding(.top, normalizeHeight(26))
                        .onTapGesture {
                            toggleCircleExclusive()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                                withAnimation {
                                    if (imageColored == true) {
                                        onImageTap()
                                    }else{
                                        onAvatarTap()
                                    }
                                }
                            }
                        }
                        .accessibilityAddTraits(.isButton)   // 15.4 · VoiceOver: bu görsel bir KUMANDA
                        .accessibilityLabel(AppLocale.t("a11y.minerift.chooseAvatar"))
                }
                
                VStack{
                    Button {
                        //
                    } label: {
                        Image("CaretDownFill")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(.colorSurfaceDark)
                            .frame(width: normalizeWidth(30), height: normalizeHeight(30))
                    }
                    
                    Button {
                        //
                    } label: {
                        Image("CaretDownFill")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(.colorSurfaceDark)
                            .frame(width: normalizeWidth(30), height: normalizeHeight(30))
                    }
                    
                }
                .padding(.leading, normalizeWidth(30))
                
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.top, normalizeHeight(36))
            .padding(.horizontal, normalizeWidth(30))
            
            Image("joystick")
                .resizable()
                .frame(width: normalizeWidth(65), height: normalizeHeight(70))
            .padding(.top, normalizeHeight(100))
            
            Spacer()
        }
    }
}

#Preview {
    MineRiftSecondPage()
}
