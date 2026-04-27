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
            ReaderLoadingView()
                .allowsHitTesting(true)
                .transition(.opacity.animation(.easeOut(duration: 0.18)))
                .zIndex(1000)
        }
    }
}
