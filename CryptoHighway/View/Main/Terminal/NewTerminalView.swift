import SwiftUI

struct NewTerminalView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel


    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                HeaderView(
                    selectedTab: .constant(4),
                    avatarUrl: authVM.user?.avatarUrl ?? "Unknown",
                    isHidden: true
                )

                TerminalTabs(selectedTab: $router.selectedTerminalTab)
                    .padding(.top, normalizeHeight(8))
                    .padding(.horizontal, normalizeWidth(16))

                switch router.selectedTerminalTab {
                case .caravan:
                    TerminalCaravanView()
                case .signal:
                    Signal(onOpenMarket: { router.selectedTerminalTab = .crypto })
                case .item:
                    TerminalItemView()
                case .crypto:
                    CryptoView()
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            userVM.getUserWallet()
        }
        .onChange(of: router.terminalDeeplink) { _, deeplink in
            if let deeplink {
                router.selectedTerminalTab = deeplink
                router.terminalDeeplink = nil
            }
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
