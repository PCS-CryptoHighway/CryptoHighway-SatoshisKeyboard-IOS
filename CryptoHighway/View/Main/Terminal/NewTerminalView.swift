import SwiftUI

struct NewTerminalView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var router: MainFlowRouter
    // userVM observation TerminalWalletPrefetch leaf'ine taşındı — wallet publish'lerinde
    // NewTerminalView re-render olmaz, sadece prefetch leaf'i tetiklenir.

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                /// Top-Navigator
                HeaderView(
                    avatarUrl: authVM.user?.avatarUrl ?? "Unknown"
                )

                TerminalTabs(selectedTab: $router.selectedTerminalTab)
                    .padding(.top, normalizeHeight(20))
                    .padding(.horizontal, normalizeWidth(16))

                switch router.selectedTerminalTab {
                case .store:
                    TerminalCaravanView()
                case .item:
                    TerminalItemView()
                case .signal:
                    // LFA-only launch: Signal tab gizli. Saved state .signal ise store'a düş.
                    TerminalCaravanView()
                }
            }

            // Görünmez leaf — sadece wallet prefetch için userVM'e abone.
            TerminalWalletPrefetch()
        }
        .toolbar(.hidden, for: .navigationBar)
        .onChange(of: router.terminalDeeplink) { _, deeplink in
            if let deeplink {
                router.selectedTerminalTab = deeplink
                router.terminalDeeplink = nil
            }
        }
        .pageTitle("Terminal")
    }
}

// MARK: - Wallet prefetch (scoped userVM observer)

private struct TerminalWalletPrefetch: View {
    @EnvironmentObject var userVM: UserViewModel

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .allowsHitTesting(false)
            .onAppear {
                userVM.getUserWallet()
            }
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        NewTerminalView()
            .environmentObject(UserViewModel())
            .environmentObject(RealTimeViewModel())
            .environmentObject(MarketPlaceViewModel())
            .environmentObject(UserViewModel())
            .environmentObject(AuthViewModel())
    }
}
