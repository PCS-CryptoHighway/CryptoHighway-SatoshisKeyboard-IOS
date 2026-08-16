//
//  MineRiftGameOptions.swift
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

struct MineRiftGameOptions: View {
    var selectedBoydImageName: String? = nil
    var selectedAvatarImageName: String? = nil
    var arrowAction: () -> Void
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
            
            ZStack(alignment: .top){
                Image(selectedBoydImageName ?? "minerift")
                    .resizable()
                    .frame(width: normalizeWidth(221), height: normalizeHeight(280))
                    .padding(.top, normalizeHeight(36))
                
                Image(selectedAvatarImageName ?? "circle")
                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                    .foregroundStyle(.colorSurfaceDark3)
                    .padding(.top, normalizeHeight(62))
            }
            
            VStack(spacing: normalizeHeight(14)){
                Button {
                    //MARK: Solo Game
                } label: {
                    Text("Solo")
                        .font(.dmSans(normalize(16), weight: .regular))
                        .foregroundStyle(.colorTextMutedDark2)
                }
                
                Button {
                    //MARK: Solo Game
                } label: {
                    Text("Party")
                        .font(.dmSans(normalize(16), weight: .regular))
                        .foregroundStyle(.colorTextMutedDark2)
                }
                
                Button {
                    //MARK: Solo Game
                } label: {
                    Text("Create")
                        .font(.dmSans(normalize(16), weight: .regular))
                        .foregroundStyle(.colorTextMutedDark2)
                }
                
                Button {
                    //MARK: Solo Game
                } label: {
                    Text("Join")
                        .font(.dmSans(normalize(16), weight: .regular))
                        .foregroundStyle(.colorTextMutedDark2)
                }
            }
            .padding(.top, normalizeHeight(50))
            
            
            Spacer()
        }
    }
}

