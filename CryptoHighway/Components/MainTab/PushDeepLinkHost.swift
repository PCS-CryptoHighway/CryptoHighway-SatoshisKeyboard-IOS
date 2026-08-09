//
//  PushDeepLinkHost.swift
//  CryptoHighway
//
//  Uzak-push deepLink'lerinin tüketicisi — MainTabView overlay'inde LEAF
//  (kök yalnız @AppStorage okur — AttributeGraph dersi korunur; reaktif
//  abonelik bu izole host'ta yaşar). Yol haritası backend şablonlarının
//  deepLink sözlüğüyle birebir; bilinmeyen yol güvenli no-op.
//

import SwiftUI

struct PushDeepLinkHost: View {
    @EnvironmentObject private var router: MainFlowRouter

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .allowsHitTesting(false)
            .onAppear {
                // Cold-start: bildirim UI'dan önce geldiyse burada tüketilir.
                if let path = PushDeepLinkRouter.shared.consumePending() {
                    route(path)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: PushDeepLinkRouter.notificationName)) { _ in
                if let path = PushDeepLinkRouter.shared.consumePending() {
                    route(path)
                }
            }
    }

    private func route(_ path: String) {
        switch path {
        case "/terminal":
            router.selectedBottomTab = .main
        case "/pro":
            router.selectedBottomTab = .pro
        case "/lfa":
            router.selectedBottomTab = .lfa
        case "/store":
            router.pushPurchase()
        case "/signals":
            router.pushSignal()
        case "/market/deployments":
            router.pushTrade()
        default:
            // Bilinmeyen yol: no-op — eski build yeni şablon linkinde kırılmaz.
            break
        }
    }
}
