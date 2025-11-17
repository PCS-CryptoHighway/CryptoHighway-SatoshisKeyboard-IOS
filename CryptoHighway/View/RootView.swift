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
                if hasSeenOnboarding {
                    AuthOptions()
                } else {
                    Onboarding(onFinished: {
                        hasSeenOnboarding = true
                    })
                }
            }
            .navigationDestination(for: AuthFlowRouter.Screen.self, destination: router.destinationView)
        }
    }
}
