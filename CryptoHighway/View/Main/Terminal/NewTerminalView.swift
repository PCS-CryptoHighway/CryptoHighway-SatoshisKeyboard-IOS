import SwiftUI

struct NewTerminalView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var router: MainFlowRouter

    @State private var selectedTab: TerminalTab = .crypto

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                HeaderView(
                    selectedTab: .constant(4),
                    avatarUrl: authVM.user?.avatarUrl ?? "Unknown",
                    isHidden: true
                )

                TerminalTabs(selectedTab: $selectedTab)
                    .padding(.top, normalizeHeight(8))
                    .padding(.horizontal, normalizeWidth(16))

                switch selectedTab {
                case .caravan:
                    Color.clear
                case .signal:
                    Color.clear
                case .item:
                    TerminalItemView()
                case .crypto:
                    CryptoView()
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onChange(of: selectedTab) { _, tab in
            if tab == .signal {
                selectedTab = .crypto
                router.pushSignal()
            }else if tab == .caravan {
                selectedTab = .crypto
                router.pushTerminalCaravan()
            }
        }
        .onChange(of: router.terminalDeeplink) { _, deeplink in
            if let deeplink {
                selectedTab = deeplink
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
            .environmentObject(AuthViewModel())
    }
}
