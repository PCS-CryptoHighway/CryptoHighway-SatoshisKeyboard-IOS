//
//  GlobalLoadingOverlayHost.swift
//  CryptoHighway
//
//  MainTabView root'u router.isLoadingDestination'ı doğrudan observe etmesin.
//  isLoadingDestination değiştiğinde yalnız bu leaf re-render olur.
//  Pattern: LFAOnegetsuOverlayHost ile aynı (scoped observer).
//

import SwiftUI

struct GlobalLoadingOverlayHost: View {
    @EnvironmentObject var router: MainFlowRouter

    var body: some View {
        if router.isLoadingDestination {
            // ADIM-6 [17] — nötr oyuncuda (worn yok) perdenin alt imzası
            // boş kalıyordu; markanın figürü İSİMLENDİRİLİR (öğretilmez).
            // Worn varken unvan kazanır — note yalnız nötr dalda çizilir.
            ReaderLoadingView(note: AppLocale.t("loading.firstMaster"))
                .allowsHitTesting(true)
                .transition(.opacity.animation(.easeOut(duration: 0.18)))
                .zIndex(1000)
        }
    }
}
