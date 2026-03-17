import SwiftUI

struct NewTerminalView: View {
    @EnvironmentObject var authVM: AuthViewModel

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
                    .padding(.bottom, normalizeHeight(20))
                    .padding(.horizontal, normalizeWidth(16))

                switch selectedTab {
                case .caravan:
                    CaravanView()
                case .signal:
                    Text("Signal")
                case .item:
                    TerminalItemView()
                case .crypto:
                    CryptoView()
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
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
