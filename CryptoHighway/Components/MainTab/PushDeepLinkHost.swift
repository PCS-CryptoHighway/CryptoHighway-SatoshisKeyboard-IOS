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
            // N-05 (2026-08-11): `.lfa` sekmesi kayıtlı DEĞİL (`showLfaTab=false`);
            // bu dal bir ÖLÜ ROTAYDI — sunucu `/lfa` deep-link'i gönderiyor,
            // uygulama açılıyor, hiçbir yere gitmiyordu. LFAPlayView `.streak`
            // tag'inde yaşıyor (`MainTabView:298-314`).
            router.selectedBottomTab = .streak
        case "/activity":
            // Activity bir sekme değil; LFA sekmesine çift-tık ya da yan menü
            // ile açılıyor. Deep-link'in bir varış noktası olmalı.
            router.pushActivity()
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
