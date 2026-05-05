//
//  LFAOnegetsuOverlayHost.swift
//  CryptoHighway
//
//  MainTabView'in lfaStore'u doğrudan observe etmesini engeller.
//  isOverlayVisible değiştiğinde yalnız bu leaf re-render olur.
//  Sonuç: 30 APS gameplay'de MainTabView kökünün re-render bedeli sıfır.
//

import SwiftUI

struct LFAOnegetsuOverlayHost: View {
    @EnvironmentObject var lfaStore: LFAStore

    var body: some View {
        ZStack {
            if lfaStore.isOverlayVisible {
                OnegetsuOverlay(store: lfaStore)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .allowsHitTesting(true)
            }
        }
        .animation(.easeOut(duration: 0.15), value: lfaStore.isOverlayVisible)
    }
}
