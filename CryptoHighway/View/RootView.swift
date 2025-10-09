import SwiftUI

struct RootView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = false

    var body: some View {
        Group {
            if hasSeenOnboarding {
                AuthOptionsView() // Giriş seçenekleri ekranın
            } else {
                Onboarding(onFinished: {
                    hasSeenOnboarding = true
                })
            }
        }
    }
}