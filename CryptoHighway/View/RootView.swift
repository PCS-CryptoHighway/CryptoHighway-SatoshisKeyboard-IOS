//
//  RootView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct RootView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = false
    @EnvironmentObject private var router: AuthFlowRouter

    var body: some View {
        NavigationStack(path: $router.path) {
            Group {
                // h.53 — SK eşiği (M0 sırası) uyanışla aynı bayrağın arkasında
                // (`SKEsikKapisi`); kapalıyken bugünkü CH eşiği AYNEN.
                if SKEsikKapisi.acik {
                    SKEsikGorunumu()
                } else if hasSeenOnboarding {
                    AuthOptions()
                } else {
                    Onboarding(onFinished: {
                        hasSeenOnboarding = true
                        // MONEY IN peak-end — post-auth Welcome Carousel'i yalnız
                        // YENİ kullanıcı akışında kurulur (mevcut kullanıcılar bu
                        // yoldan hiç geçmez → carousel yapısal olarak görünmez).
                        UserDefaults.standard.set(true, forKey: "welcomeCarouselPending")
                    })
                }
            }
            .navigationDestination(for: AuthFlowRouter.Screen.self, destination: router.destinationView)
        }
    }
}
