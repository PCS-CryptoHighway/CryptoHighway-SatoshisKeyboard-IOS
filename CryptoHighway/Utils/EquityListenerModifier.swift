// EquityListenerModifier.swift

import SwiftUI

/// Ensures wallet data is loaded and stays fresh via live WebSocket updates.
/// Live subscriptions are now handled by UserViewModel.startLiveUpdates() at app level.
/// This modifier just ensures initial load on appear.
struct EquityListenerModifier: ViewModifier {
    @ObservedObject var userVM: UserViewModel

    func body(content: Content) -> some View {
        content
            .onAppear {
                if userVM.wallet == nil {
                    userVM.getUserWallet()
                }
                if userVM.goldBakiyesi == nil {
                    userVM.fetchGoldItem()
                }
            }
    }
}

extension View {
    func listenToLiveEquity(using userVM: UserViewModel) -> some View {
        self.modifier(EquityListenerModifier(userVM: userVM))
    }
}
