// LiveDataModifier.swift

import SwiftUI

struct EquityListenerModifier: ViewModifier {
    @ObservedObject var userVM: UserViewModel
    
    // Bağlantının durumunu modifier içinde takip edelim
    @State private var didConnect = false
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                
                // 1. Statik veriyi hemen çek
                if userVM.wallet == nil {
                    userVM.getUserWallet()
                }
                
                // 2. Socket bağlantısı (Daha önce bağlanmadıysa)
                if !didConnect {
                    didConnect = true
                    RealTimeCenter.shared.connect()
                }
                
                // 3. Güvenli Gecikmeli Başlatma (Crash/Freeze önlemek için)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    RealTimeCenter.shared.subscribePresence()
                    userVM.startListeningToEquity()
                }
            }
            .onDisappear {
                userVM.stopListeningToEquity()
            }
    }
}

// Kullanımı kolaylaştırmak için Extension
extension View {
    func listenToLiveEquity(using userVM: UserViewModel) -> some View {
        self.modifier(EquityListenerModifier(userVM: userVM))
    }
}
