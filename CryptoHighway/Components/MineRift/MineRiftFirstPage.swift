//
//  MineRiftFirstPage.swift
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

struct MineRiftFirstPage: View {
    var selectedBodyImageName: String? = nil
    var selectedAvatarImageName: String? = nil
    var robotAction: () -> Void = { }
    var gearAction: () -> Void = { }
    var imageAction: () ->  Void = { }
    var body: some View {
        VStack{
            HStack(alignment: .top) {
                
                ZStack(alignment: .top) {
                    Image(selectedBodyImageName ?? "minerift")
                        .resizable()
                        .frame(width: normalizeWidth(221), height: normalizeHeight(280))
                        .onTapGesture {
                            withAnimation {
                                robotAction()
                            }
                        }
                        .accessibilityAddTraits(.isButton)   // 15.4 · VoiceOver: bu görsel bir KUMANDA
                        .accessibilityLabel(AppLocale.t("a11y.minerift.editBody"))
                    
                    Image(selectedAvatarImageName ?? "circle")
                        .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                        .foregroundStyle(Color.rdlGirdi)
                        .padding(.top, normalizeHeight(24))
                }
                
                
                CircularButton(imageName: "GearSix"){
                    //MARK: Settings
                    withAnimation {
                        gearAction()
                    }
                }
                .padding(.leading, normalizeWidth(32))
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.horizontal, normalizeWidth(32))
            .padding(.top, normalizeHeight(64))
            
            ImageButton(imageName: "cekic_icon", action: {
                //MARK: Cekic Button
                withAnimation{
                    imageAction()
                }
            })
            .padding(.top, normalizeHeight(48))
            
            StrokeText(text: AppLocale.t("rift.rate.daily"))
                .padding(.top, normalizeHeight(48))
            
            Spacer()
        }
    }
}

#Preview {
    MineRiftFirstPage()
}
