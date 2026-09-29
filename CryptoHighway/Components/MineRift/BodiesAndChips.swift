//
//  BodiesAndChips.swift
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

struct BodiesAndChips: View {
    @Binding var selection: Int
    var items: [String] = ["Bodies", "Chips", "Controller"]
    var onImageSelect: (String) -> Void
    var onAvatarSelect: (String) -> Void
    var onControllerSelect: (String) -> Void
    private var bodiesItems: [BodiesItem] {
        BodiesItem.bodiesItems { selected in
            onImageSelect(selected)
        }
    }
    private var avatarItems: [BodiesItem] {
        BodiesItem.avatarItems { selected in
            onAvatarSelect(selected)
        }
    }
    
    private var controllersItems: [ControllersItem]{
        ControllersItem.controllersItems { selected in
            onControllerSelect(selected)
        }
    }
  
    var body: some View {
        ZStack{
            (TemaYonetici.ortak.etkinTema == .pro ? Color.colorSurfaceDark : Color.rdlDerinlik)
                .ignoresSafeArea()
            
            VStack{
                
                RoundedRectangle(cornerRadius: normalize(100))
                    .frame(width: normalizeWidth(40), height: normalizeHeight(3))
                    .foregroundStyle(.colorTextMutedDark)
                    .padding(.top, normalizeHeight(8))
                    .padding(.bottom, normalizeHeight(20))
                
                UnderlineSegmentedPicker(selection: $selection, items: items, color: Color.colorPrimary1)
                    .padding(.horizontal, normalizeWidth(20))
                
                TabView(selection: $selection) {
                    ScrollView{
                        ForEach(bodiesItems.indices, id: \.self) { i in
                            bodiesItems[i]
                        }
                    }
                    .tag(0)
                    .padding(.top, normalizeHeight(8))
                    .background(
                        Color.rdlGirdi
                    )
//                    .highPriorityGesture(DragGesture())
                    
                    ScrollView{
                        ForEach(avatarItems.indices, id: \.self) { i in
                            avatarItems[i]
                        }
                    }
                    .tag(1)
                    .padding(.top, normalizeHeight(8))
                    .background(
                        Color.rdlGirdi
                    )
//                    .highPriorityGesture(DragGesture())
                    
                    ScrollView{
                        ForEach(controllersItems.indices, id: \.self) { i in
                            controllersItems[i]
                        }
                    }
                    .tag(2)
                    .padding(.top, normalizeHeight(8))
                    .background(
                        Color.rdlGirdi
                    )
//                    .highPriorityGesture(DragGesture())
                }
                .padding(.top, normalizeHeight(32))
                .onAppear {
                    DispatchQueue.main.async{
                        UIScrollView.appearance().isScrollEnabled = true
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
            }
        }
        .presentationDetents([.height(normalizeHeight(700))])
        .presentationContentInteraction(.scrolls)
    
    }
}

