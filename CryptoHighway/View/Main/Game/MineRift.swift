//
//  MineRift.swift
//  CryptoHighway
//
//  Created by Assistant on 3.09.2025.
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

struct MineRift: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @State private var selectedIndex: Int = 0
    @State private var selection: Int = 0
    @State private var selectedBodyImageName: String? = nil
    @State private var selectedAvatarImageName: String? = nil
    @State private var selectedControllerName: String? = nil
    @State private var showBodiesAndChips = false

    var pageName: String = "MineRift"

    var body: some View {
        ZStack {
            Color.colorBackgroundDark
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Header(pageName: pageName) {
                    router.pushProfile(context: .terminal)
                }

                ScoreHeading()

                TabView(selection: $selectedIndex) {
                    MineRiftFirstPage(
                        selectedBodyImageName: selectedBodyImageName,
                        selectedAvatarImageName: selectedAvatarImageName,
                        robotAction: {
                            selectedIndex = 1
                        },
                        gearAction: {
                            selectedIndex = 1
                        },
                        imageAction: {
                            selectedIndex = 2
                        }
                    )
                    .tag(0)
                    MineRiftSecondPage(
                        selectedBodyImageName: selectedBodyImageName,
                        selectedAvatarImageName: selectedAvatarImageName,
                        selectedControllerImageName: selectedControllerName,
                        arrowAction: {
                            selectedIndex = 0
                        },
                        onImageTap: {
                            showBodiesAndChips = true
                            selection = 0
                        },
                        onAvatarTap: {
                            showBodiesAndChips = true
                            selection = 1
                        }
                    )
                    .tag(1)
                    MineRiftGameOptions(
                        selectedBoydImageName: selectedBodyImageName,
                        selectedAvatarImageName: selectedAvatarImageName,
                        arrowAction: {
                            selectedIndex = 0
                        }
                    )
                    .tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .onAppear {
                    DispatchQueue.main.async {
                        UIScrollView.appearance().isScrollEnabled = false
                    }
                }
                // FIX (audit MEDIUM): UIScrollView.appearance() GLOBAL proxy mutasyonu geri
                // alınmıyordu → MineRift ziyaretinden sonra uygulama genelinde scroll kapalı
                // kalıyordu. Ekrandan çıkınca eski haline döndür.
                .onDisappear {
                    DispatchQueue.main.async {
                        UIScrollView.appearance().isScrollEnabled = true
                    }
                }
                Spacer()
            }
            .sheet(isPresented: $showBodiesAndChips) {
                BodiesAndChips(
                    selection: $selection,
                    onImageSelect: { name in
                        selectedBodyImageName = name
                        withAnimation {
                            showBodiesAndChips = false
                            selectedIndex = 1
                        }
                    },
                    onAvatarSelect: { name in
                        selectedAvatarImageName = name
                        withAnimation {
                            showBodiesAndChips = false
                            selectedIndex = 1
                        }
                    },
                    onControllerSelect: { name in
                        selectedControllerName = name
                        withAnimation {
                            showBodiesAndChips = false
                            selectedIndex = 1
                        }
                    }
                )
            }

        }
    }
}

#Preview {
    MineRift()
        .environmentObject(UserViewModel())
}
