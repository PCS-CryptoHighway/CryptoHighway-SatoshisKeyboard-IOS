// LiveDataModifier.swift

import SwiftUI

/// Artık sadece wallet verilerini yenilemek için kullanılıyor.
/// Real-time subscription'lar RealTimeViewModel tarafından app-level'da yönetiliyor.
struct EquityListenerModifier: ViewModifier {
    @ObservedObject var userVM: UserViewModel
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                // Wallet verilerini yenile
                if userVM.wallet == nil {
                    userVM.getUserWallet()
                }
            }
    }
}

// Kullanımı kolaylaştırmak için Extension
extension View {
    func listenToLiveEquity(using userVM: UserViewModel) -> some View {
        self.modifier(EquityListenerModifier(userVM: userVM))
    }
}
