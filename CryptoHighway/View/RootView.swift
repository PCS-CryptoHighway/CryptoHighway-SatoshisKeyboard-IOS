//
//  RootView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//


import SwiftUI

struct RootView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = false

    var body: some View {
        NavigationStack{
            Group {
                if hasSeenOnboarding {
                    AuthOptions() // Giriş seçenekleri ekranın
                } else {
                    Onboarding(onFinished: {
                        hasSeenOnboarding = true
                    })
                }
            }
        }
    }
}
